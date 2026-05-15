using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class InitReclamationPaiementController : ApiController
    {
        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string identifier, string montant, string numero_phone, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {

                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    SqlTransaction transaction;
                    transaction = conn.BeginTransaction("SampleTransaction");
                    cmd.Connection = conn;
                    cmd.Transaction = transaction;
                    try
                    {
                        if (identifier.Substring(0, 3) == "vti")
                        {
                            cmd.CommandText = "insert into reclamation_paiement select GETUTCDATE(),info_json,'',heurepaiement,phonepayeur,montant,nombre, 0,null,null,0 from paiementmobilevti where info_json='" + identifier + "' and montant='" + montant + "' and phonepayeur='" + numero_phone + "'";
                        }
                        if (identifier.Substring(0, 3) == "vtn")
                        {
                            cmd.CommandText = "insert into reclamation_paiement select GETUTCDATE(),info_json,'',heurepaiement,phonepayeur,montant,nombre, 0,null,null,0 from paiementmobilevtn where info_json='" + identifier + "' and montant='" + montant + "' and phonepayeur='" + numero_phone + "'";
                        }
                        if (identifier.Substring(0, 3) == "lti")
                        {
                            cmd.CommandText = "insert into reclamation_paiement select GETUTCDATE(),info_json,'',heurepaiement,phonepayeur,montant,'0' as nombre, 0,null,null,0 from paiementmobilelit where info_json='" + identifier + "' and montant='" + montant + "' and phonepayeur='" + numero_phone + "'";
                        }
                        if (identifier.Substring(0, 3) != "lti" && identifier.Substring(0, 3) != "vtn" && identifier.Substring(0, 3) != "vti")
                        {
                            cmd.CommandText = "insert into reclamation_paiement select GETUTCDATE(),idRequete,'',heurepaiement,phonepayeur,montant,nbretickets as nombre, 0,null,null,0 from paiementussd where idRequete='" + identifier + "' and montant='" + montant + "' and phonepayeur='" + numero_phone + "'";

                        }
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                        StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Insert done" });

                    }
                    catch (Exception ex)
                    {
                        //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                        //Console.WriteLine("  Message: {0}", ex.Message);
                        try
                        {
                            transaction.Rollback();
                        }
                        catch (Exception ex2)
                        {
                            Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                            Console.WriteLine("  Message: {0}", ex2.Message);
                        }
                    }
                    conn.Close();


                }
            }
            catch (Exception ex)
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });

            }

            return new JsonResult()
            {
                Data = StatusList,
                JsonRequestBehavior = JsonRequestBehavior.AllowGet
            };

        }

        // PUT api/<controller>/5
        public void Put(int id, [FromBody]string value)
        {
        }

        // DELETE api/<controller>/5
        public void Delete(int id)
        {
        }
    }
}