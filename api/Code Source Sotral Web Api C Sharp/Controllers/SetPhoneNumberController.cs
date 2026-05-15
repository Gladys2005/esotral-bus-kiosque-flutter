using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Web;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class SetPhoneNumberController : ApiController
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

        public JsonResult Post(string tag_id, string phone, string nom, string prenoms, string numero_carte_etudiant, string annee_academique, string date_expiration, string agent_id, string mission_kiosque_detail_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            var num_phone_exist = "";
            var id = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                        conn.Open();
                        SqlCommand cmd0 = conn.CreateCommand();
                        cmd0.CommandText = "select id,numero_phone from puces_nfc where tag_id_puce='" + tag_id + "'";
                        cmd0.CommandType = System.Data.CommandType.Text;
                        cmd0.CommandTimeout = 0;
                        SqlDataReader rd2 = cmd0.ExecuteReader();
                        if (!rd2.HasRows)
                        {
                            StatusList.Add(new Status { StatusCode = "100", StatusMessage = "Puce inexistante" });
                            num_phone_exist = null;
                        }
                        else
                        {

                            while (rd2.Read())
                            {
                                num_phone_exist = rd2["numero_phone"].ToString().Trim();
                            }
                        }
                    conn.Close();


                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    SqlTransaction transaction;
                    transaction = conn.BeginTransaction("SampleTransaction");
                    cmd.Connection = conn;
                    cmd.Transaction = transaction;
                    try
                    {
                        if (num_phone_exist == "")
                        {
                            cmd.CommandText = "update puces_nfc set numero_phone='" + phone + "' where tag_id_puce='" + tag_id + "'";
                            cmd.ExecuteNonQuery();

                            StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Update done" });

                            if (date_expiration == null)
                            {
                                cmd.CommandText = "insert into users values ('','" + nom.Replace("'", "''") + "','" + prenoms.Replace("'", "''") + "','','','6',(select numero_puce from Puces_NFC where tag_id_puce= '" + tag_id + "'),'','','','',getutcdate(),null,'" + annee_academique + "','" + numero_carte_etudiant + "',null)";
                            }
                            else
                            {
                                cmd.CommandText = "insert into users values ('','" + nom.Replace("'", "''") + "','" + prenoms.Replace("'", "''") + "','','','6',(select numero_puce from Puces_NFC where tag_id_puce= '" + tag_id + "'),'','','','',getutcdate(),null,'" + annee_academique + "','" + numero_carte_etudiant + "','" + DateTime.Parse(date_expiration) + "')";
                            }
                            cmd.ExecuteNonQuery();

                            cmd.CommandText = "insert into LIAISON_PUCE values ('" + tag_id + "','" + agent_id + "','" + mission_kiosque_detail_id + "')";
                            cmd.ExecuteNonQuery();

                        }

                        else if (num_phone_exist != "" && num_phone_exist != null)
                        {
                            StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Puce déja liée à un client" });
                        }
                        transaction.Commit();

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