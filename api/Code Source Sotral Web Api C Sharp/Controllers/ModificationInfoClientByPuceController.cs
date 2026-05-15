using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class ModificationInfoClientByPuceController : ApiController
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

        public class UserInfo
        {
            public string id { get; set; }
            public string numero_phone { get; set; }
            public string tag_id { get; set; }
            public string numero_puce { get; set; }
            public string nom { get; set; }
            public string prenoms { get; set; }
            public string numero_carte_etudiant { get; set; }
            public string annee_academique { get; set; }
            public string status { get; set; }
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }

        }

         public class Status
            {
                public string StatusCode { get; set; }
                public string StatusMessage { get; set; }
            }


        // POST api/<controller>
        public JsonResult Post(string tag_id, string phone, string nom, string prenoms, string numero_carte_etudiant, string annee_academique, string date_expiration, string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var UserInfo = new List<UserInfo>();
            var statuspuce = "";
            var numero_puce = "";
            var StatusList = new List<Status>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn32 = new SqlConnection(connString);

            conn32.Open();
            SqlCommand command1 = conn32.CreateCommand();
            command1.CommandText = "select numero_puce from Puces_NFC where tag_id_puce='" + tag_id.Replace("%20", " ") + "'";
            command1.CommandType = CommandType.Text;
            command1.CommandTimeout = 0;
            SqlDataReader rd2 = command1.ExecuteReader();
            if (rd2.HasRows)
            {
                while (rd2.Read())
                    numero_puce = rd2["numero_puce"].ToString().Trim();
            }
            conn32.Close();

            if (numero_puce == "")
            {
                StatusList.Add(new Status { StatusCode = "401", StatusMessage = "Tag ID inexistant" });

            }
            else
            {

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
                                cmd.CommandText = "update users set nom='" + nom.Replace("'", "''") + "', prenoms='" + prenoms.Replace("'", "''") + "',numero_carte_etudiant='" + numero_carte_etudiant + "',annee_academique='" + annee_academique + "',date_exp='" + date_expiration + "' where puce=(select numero_puce from Puces_NFC where tag_id_puce='" + tag_id.Replace("%20", " ") + "')";
                                cmd.ExecuteNonQuery();

                                if (phone != null)
                                {
                                    cmd.CommandText = "update Puces_NFC set numero_phone='" + phone + "' where tag_id_puce='" + tag_id.Replace("%20", " ") + "'";
                                    cmd.ExecuteNonQuery();
                                }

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
                        //result[0] = "Erreur rencontrée lors de la lecture des données";
                        //result[1] = ex.ToString();
                        StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });

                    }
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