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
    public class ControlTicketNumController : ApiController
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
        public JsonResult Post(string tag_id,string course_id,string agent_id,string ticket_id, [FromBody]string value)
        {
            string[] result = new string[3];
            string ticketid = "";
            var Statuslist = new List<Status>();
            var status = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn1 = new SqlConnection(connString);

            if (ticket_id != null)
            {
                conn1.Open();
                SqlCommand cmd = conn1.CreateCommand();
                SqlTransaction transaction;
                transaction = conn1.BeginTransaction("SampleTransaction");
                cmd.Connection = conn1;
                cmd.Transaction = transaction;
                try
                {
                    cmd.CommandText = "INSERT into scan_ticket values ('" + ticket_id + "','','2',getutcdate(),'" + agent_id + "')";
                    cmd.ExecuteNonQuery();
                    transaction.Commit();
                    //Console.WriteLine("Both records are written to database.");
                    Statuslist.Add(new Status { StatusCode = "200", StatusMessage = "Ticket valide" });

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
                conn1.Close();
            }
            else
            {
                conn1.Open();
                SqlCommand cmd32 = conn1.CreateCommand();
                cmd32.CommandText = "select status from Puces_NFC where tag_id_puce = '" + tag_id + "'";
                cmd32.CommandType = System.Data.CommandType.Text;
                cmd32.CommandTimeout = 0;
                SqlDataReader rd32 = cmd32.ExecuteReader();
                if (!rd32.HasRows)
                {
                }
                else
                {

                    while (rd32.Read())
                    {
                        status = rd32["status"].ToString().Trim();
                    }

                }
                conn1.Close();

                if (status != "True")
                {
                    Statuslist.Add(new Status { StatusCode = "400", StatusMessage = "Puce inactive" });
                    return new JsonResult()
                    {
                        Data = Statuslist,
                        JsonRequestBehavior = JsonRequestBehavior.AllowGet
                    };

                }
                else
                {

                    try
                    {
                        using (SqlConnection conn = new SqlConnection(connString))
                        {
                            conn.Open();
                            SqlCommand cmd = conn.CreateCommand();
                            cmd.CommandText = "select tc.id from Puces_NFC P JOIN Users U ON (P.numero_puce = U.puce) JOIN Vente_Ticket V ON (V.client_puce_id = U.id) JOIN Ticket Tc ON (V.id = Tc.vente_ticket_id) WHERE Tc.course_id ='" + course_id + "' AND  P.tag_id_puce = '" + tag_id + "' AND V.type_ticket_id = 2 and tc.id not in (select ticket_id from scan_ticket where type_scan_id='2') ORDER BY tc.id";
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
                                    ticketid = rd["id"].ToString().Trim();
                                }

                                Statuslist.Add(new Status { StatusCode = "200", StatusMessage = "Ticket valide" });


                            }
                            conn.Close();

                            if (ticketid != "")
                            {
                                conn.Open();
                                SqlTransaction transaction;
                                transaction = conn.BeginTransaction("SampleTransaction");
                                cmd.Connection = conn;
                                cmd.Transaction = transaction;
                                try
                                {
                                    cmd.CommandText = "INSERT into scan_ticket values ('" + ticketid + "','','2',getutcdate(),'" + agent_id + "')";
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
                }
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