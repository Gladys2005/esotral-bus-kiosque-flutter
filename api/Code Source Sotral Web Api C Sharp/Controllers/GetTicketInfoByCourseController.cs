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
    public class GetTicketInfoByCourseController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class TicketInfo{
            public string nbTicketImpValides { get; set; }
            public string nbTicketNumValides { get; set; }
            public string nbTicketImpControles { get; set; }
            public string nbTicketNumControles { get; set; }
            public string nbTicketImpFraude { get; set; }
            public string nbTicketNumFraude { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string course_id,string mission_detail_id,string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var TicketInfo = new List<TicketInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "WITH V (type_scan_id, agent_scan_id, course_id, type_ticket_id, nb) AS (SELECT S.type_scan_id, S.agent_scan_id, T.course_id, type_ticket_id,  COUNT(DISTINCT CONCAT(S.agent_scan_id, '-', T.course_id, '-', T.id)) nb FROM Vente_Ticket Vt  JOIN Ticket T ON T.vente_ticket_id = Vt.id JOIN Scan_Ticket S ON S.ticket_id = T.id WHERE ('" + agent_id + "' = '' OR agent_scan_id = '" + agent_id + "' ) GROUP BY type_scan_id, agent_scan_id, T.course_id, type_ticket_id UNION SELECT 3 as type_scan_id, CAST(registerer_id AS INT) as agent_scan_id, course_id, IIF(codeQR > '', 1, 2) as type_ticket_id,  COUNT(DISTINCT CONCAT(registerer_id, '-', client_id, '-', codeQR)) nb FROM litiges WHERE ('" + agent_id + "' = '' OR registerer_id = '" + agent_id + "' ) GROUP BY registerer_id, course_id, IIF(codeQR > '', 1, 2)) SELECT C.id, ISNULL(T_ImpV.nb_, 0) as nbTicketImpValides,  ISNULL(T_NumV.nb_, 0) as nbTicketNumValides,  ISNULL(T_ImpC.nb_, 0) as nbTicketImpControles,  ISNULL(T_NumC.nb_, 0) as nbTicketNumControles,  ISNULL(T_ImpF.nb_, 0) as nbTicketImpFraude,  ISNULL(T_NumF.nb_, 0) as nbTicketNumFraude FROM Courses C LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 1 AND type_scan_id = 1 GROUP BY course_id) T_ImpV ON (C.id = T_ImpV.course_id) LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 2 AND type_scan_id = 1 GROUP BY course_id) T_NumV ON (C.id = T_NumV.course_id) LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 1 AND type_scan_id = 2 GROUP BY course_id) T_ImpC ON (C.id = T_ImpC.course_id) LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 2 AND type_scan_id = 2 GROUP BY course_id) T_NumC ON (C.id = T_NumC.course_id) LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 1 AND type_scan_id = 3 GROUP BY course_id) T_ImpF ON (C.id = T_ImpF.course_id) LEFT JOIN (SELECT course_id, SUM(nb) AS nb_ FROM V WHERE type_ticket_id = 2 AND type_scan_id = 3 GROUP BY course_id) T_NumF ON (C.id = T_NumF.course_id) WHERE  1 = 1 and ('" + course_id + "' = '' OR C.id = '" + course_id + "') and ('" + mission_detail_id + "' = '' OR C.mission_details_id =  '" + mission_detail_id + "');";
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
                            TicketInfo.Add(new TicketInfo
                            {
                                nbTicketImpValides = rd["nbTicketImpValides"].ToString().Trim(),
                                nbTicketNumValides = rd["nbTicketNumValides"].ToString().Trim(),
                                nbTicketImpControles = rd["nbTicketImpControles"].ToString().Trim(),
                                nbTicketNumControles = rd["nbTicketNumControles"].ToString().Trim(),
                                nbTicketImpFraude = rd["nbTicketImpFraude"].ToString().Trim(),
                                nbTicketNumFraude = rd["nbTicketNumFraude"].ToString().Trim(),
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
                Data = TicketInfo,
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