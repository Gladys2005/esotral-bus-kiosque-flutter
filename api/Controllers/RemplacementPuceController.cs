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
    public class RemplacementPuceController : ApiController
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

        public JsonResult Post(string numero_phone, string new_tag_id, string agent_id, string mission_kiosque_detail_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            string numero_puce_new = "";
            string numero_puce_old = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd1 = conn.CreateCommand();
                    cmd1.CommandText = "select numero_puce from Puces_NFC where numero_phone='" + numero_phone + "'";
                    cmd1.CommandType = System.Data.CommandType.Text;
                    cmd1.CommandTimeout = 0;
                    SqlDataReader rd1 = cmd1.ExecuteReader();
                    if (!rd1.HasRows)
                    {
                        //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                    }
                    else
                    {

                        while (rd1.Read())
                        {
                            numero_puce_old = rd1["numero_puce"].ToString().Trim();
                        }

                    }
                    conn.Close();

                    conn.Open();
                    SqlCommand cmd11 = conn.CreateCommand();
                    cmd11.CommandText = "select numero_puce from Puces_NFC where tag_id_puce='" + new_tag_id + "'";
                    cmd11.CommandType = System.Data.CommandType.Text;
                    cmd11.CommandTimeout = 0;
                    SqlDataReader rd11 = cmd11.ExecuteReader();
                    if (!rd11.HasRows)
                    {
                        //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                    }
                    else
                    {

                        while (rd11.Read())
                        {
                            numero_puce_new = rd11["numero_puce"].ToString().Trim();
                        }

                    }
                    conn.Close();

                    if (numero_puce_new != "")
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        SqlTransaction transaction;
                        transaction = conn.BeginTransaction("SampleTransaction");
                        cmd.Connection = conn;
                        cmd.Transaction = transaction;
                        try
                        {
                            cmd.CommandText = "update users set puce='" + numero_puce_new + "' where puce='" + numero_puce_old + "'";
                            cmd.ExecuteNonQuery();

                            cmd.CommandText = "update Puces_NFC set numero_phone='' where numero_phone='" + numero_phone + "'";
                            cmd.ExecuteNonQuery();

                            cmd.CommandText = "update Puces_NFC set numero_phone='" + numero_phone + "' where tag_id_puce='" + new_tag_id + "'";
                            cmd.ExecuteNonQuery();

                            cmd.CommandText = "insert into LIAISON_PUCE values ('" + new_tag_id + "','" + agent_id + "','" + mission_kiosque_detail_id + "')";
                            cmd.ExecuteNonQuery();

                            transaction.Commit();
                            StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Remplacement éffectué" });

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