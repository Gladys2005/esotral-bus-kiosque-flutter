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
    public class EndMissionController : ApiController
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
        public JsonResult Post(string mission_bus_id, string bus_id,string agent_id, [FromBody]string value)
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
                        cmd.CommandText = "update missions_details set dateheure_fin=getutcdate() where mission_bus_id='" + mission_bus_id + "' and bus_id='" + bus_id + "'";
                        cmd.ExecuteNonQuery();

                        cmd.CommandText = "Update missions_bus set etat_mission=0 WHERE id='" + mission_bus_id + "'";
                        cmd.ExecuteNonQuery();

                        cmd.CommandText = "insert into historique_gestion_missions select mission_bus_id,bus_id,GETUTCDATE(),itineraire,ligne_bus_id,date_creation,id_conducteur,id_controleur,id_billetiste,'Arretée','" + agent_id + "','Douchette','0'  from Missions_details WHERE mission_bus_id='" + mission_bus_id + "'";
                        cmd.ExecuteNonQuery();

                        transaction.Commit();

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