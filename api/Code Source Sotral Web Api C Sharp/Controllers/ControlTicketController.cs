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
    public class ControlTicketController : ApiController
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
        public JsonResult Post(string code_qr,string course_id,string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            string ticket_id = "";
            var Statuslist = new List<Status>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "SELECT id from Ticket where code_qr='" + code_qr + "' and course_id='" + course_id + "' ORDER BY id ASC";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                        Statuslist.Add(new Status { StatusCode = "400", StatusMessage = "Ticket invalide" });
                    }
                    else
                    {

                        while (rd.Read())
                        {
                            ticket_id= rd["id"].ToString().Trim();
                        }

                        Statuslist.Add(new Status { StatusCode = "200", StatusMessage = "Ticket valide" });


                    }
                    conn.Close();

                    if (ticket_id != "")
                    {
                        conn.Open();
                        SqlTransaction transaction;
                        transaction = conn.BeginTransaction("SampleTransaction");
                        cmd.Connection = conn;
                        cmd.Transaction = transaction;
                        try
                        {
                            cmd.CommandText = "INSERT into scan_ticket values ('" + ticket_id + "','" + code_qr + "','2',getutcdate(),'" + agent_id + "')";
                            cmd.ExecuteNonQuery();
                            transaction.Commit();
                            //Console.WriteLine("Both records are written to database.");
                            result[0] = "OK";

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
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            return new JsonResult()
            {
                Data = Statuslist,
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