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
    public class AddPuceController : ApiController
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
        public JsonResult Post(string tag_id, string num_puce, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();

            string tag_id_old = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn = new SqlConnection(connString);
            conn.Open();
            SqlCommand cmd1 = conn.CreateCommand();
            cmd1.CommandText = "select id from Puces_NFC where tag_id_puce='" + tag_id + "'";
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
                    tag_id_old = rd1["id"].ToString().Trim();
                }

            }
            conn.Close();

            if (tag_id_old == "")
            {
                try
                {
                    using (conn )
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        SqlTransaction transaction;
                        transaction = conn.BeginTransaction("SampleTransaction");
                        cmd.Connection = conn;
                        cmd.Transaction = transaction;
                        try
                        {
                            cmd.CommandText = "INSERT into Puces_NFC values ('" + tag_id + "','" + num_puce + "','',1)";
                            cmd.ExecuteNonQuery();
                            transaction.Commit();
                            StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Insert done" });

                            //Console.WriteLine("Both records are written to database.");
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
                    StatusList.Add(new Status { StatusCode = "400", StatusMessage = "Puce existante" });

                }
            }
            else
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = "Puce existante" });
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