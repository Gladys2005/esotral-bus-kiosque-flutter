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
    public class GetListeTicketValidesCourseByPuceController : ApiController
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

        public class LastMissionBusInfo
        {
            public string id { get; set; }
            public string agent_scan_id { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string course_id, string tag_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var LastMissionBusInfo = new List<LastMissionBusInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select t.id as id, S.agent_scan_id as agent_scan_id from Scan_Ticket S JOIN Ticket T ON S.ticket_id = T.id JOIN Vente_Ticket V ON T.vente_ticket_id = V.id JOIN users U ON U.id = V.client_puce_id JOIN Puces_NFC P ON U.puce = P.numero_puce where S.type_scan_id = 1 and T.course_id = '" + course_id + "' and tag_id_puce = '" + tag_id + "'";
                    cmd.CommandType = System.Data.CommandType.Text;
                    cmd.CommandTimeout = 0;
                    SqlDataReader rd = cmd.ExecuteReader();
                    if (!rd.HasRows)
                    {
                        //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                    }
                    else
                    {

                        while (rd.Read())
                        {
                            LastMissionBusInfo.Add(new LastMissionBusInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                agent_scan_id = rd["agent_scan_id"].ToString().Trim(),

                            });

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
                Data = LastMissionBusInfo,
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