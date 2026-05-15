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
    public class ActivationDesactivationController : ApiController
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

        public JsonResult Post(string numero_phone, string numero_puce, string tag_id,  string new_status, [FromBody]string value)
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
                        if (tag_id != null)
                        {
                            cmd.CommandText = "update puces_nfc set status=" + new_status + " where tag_id_puce='" + tag_id + "' ";
                        }
                        if (numero_puce != null)
                        {
                            cmd.CommandText = "update puces_nfc set status=" + new_status + " where numero_puce='" + numero_puce + "'";
                        }
                        if (numero_phone != null)
                        {
                            cmd.CommandText = "update puces_nfc set status=" + new_status + " where numero_phone='" + numero_phone + "' ";
                        }
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                        //Console.WriteLine("Both records are written to database.");
                        StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Update done" });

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