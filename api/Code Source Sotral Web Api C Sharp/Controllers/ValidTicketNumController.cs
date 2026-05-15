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
    public class ValidTicketNumController : ApiController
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

        public class Ticket
        {
            public string id { get; set; }
        }


        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string tag_id, string course_id, string nombre, string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            string ticket_id = "";
            var Statuslist = new List<Status>();
            var Ticketlist = new List<Ticket>();
            var status = "";
            var type_ligne_id = "";
            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn1 = new SqlConnection(connString);

            conn1.Open();
            SqlCommand cmd321 = conn1.CreateCommand();
            cmd321.CommandText = "select l.type_ligne_id as type_ligne_id from Courses c inner join Missions_details m on c.mission_details_id=m.id inner join Ligne_Bus l on m.ligne_bus_id=l.id where c.id='" + course_id + "'";
            cmd321.CommandType = System.Data.CommandType.Text;
            cmd321.CommandTimeout = 0;
            SqlDataReader rd321 = cmd321.ExecuteReader();
            if (!rd321.HasRows)
            {
            }
            else
            {

                while (rd321.Read())
                {
                    type_ligne_id = rd321["type_ligne_id"].ToString().Trim();
                }

            }
            conn1.Close();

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
                    cmd.CommandText = "select tc.id from Puces_NFC P JOIN Users U ON (P.numero_puce = U.puce) JOIN Vente_Ticket V ON (V.client_puce_id = U.id) JOIN Ticket Tc ON (V.id = Tc.vente_ticket_id) WHERE Tc.course_id IN (0, '') AND  P.tag_id_puce = '" + tag_id + "' AND V.type_ticket_id = 2 and v.type_ligne_id= '" + type_ligne_id + "' ORDER BY tc.id";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                        //Statuslist.Add(new Status { StatusCode = "400", StatusMessage = "Ticket invalide" });
                        Ticketlist.Add(new Ticket { id = "" });
                    }
                    else
                    {

                        while (rd.Read())
                        {
                            ticket_id= rd["id"].ToString().Trim();
                        }

                        //Statuslist.Add(new Status { StatusCode = "200", StatusMessage = "Ticket valide" });
                        Ticketlist.Add(new Ticket { id = ticket_id });


                    }
                    conn.Close();

                    conn.Open();
                    SqlTransaction transaction;
                    transaction = conn.BeginTransaction("SampleTransaction");
                    cmd.Connection = conn;
                    cmd.Transaction = transaction;
                    try
                    {
                        if (ticket_id != "")
                        {
                            cmd.CommandText = "UPDATE Ticket set course_id='" + course_id + "' where id='" + ticket_id + "' ";
                            cmd.ExecuteNonQuery();

                            cmd.CommandText = "INSERT into scan_ticket values ('" + ticket_id + "','','1',getutcdate(),'" + agent_id + "')";
                            cmd.ExecuteNonQuery();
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
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            return new JsonResult()
            {
                Data = Ticketlist,
                JsonRequestBehavior = JsonRequestBehavior.AllowGet
            };
            }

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