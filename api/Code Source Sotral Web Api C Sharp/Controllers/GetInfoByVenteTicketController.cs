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
    public class GetInfoByVenteTicketController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class TicketInfo
        { 
            public string agent_id { get; set; }
            public string nbTicketImp_espece { get; set; }
            public string nbTicketImp_flzmny { get; set; }
            public string nbTicketNum_espece { get; set; }
            public string nbTicketNum_flztmny { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string mission_kiosque_detail_id, string course_id, string agent_id,string mission_detail_id, [FromBody]string value)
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
                    cmd.CommandText = "select user_id_vendeur as agent_id, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NULL, V.nombre, 0)) as nbTicketImp_espece, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NOT NULL, V.nombre, 0)) as nbTicketImp_flzmny, sum(iif(V.type_ticket_id = 2 AND Num.id IS NULL, V.nombre, 0)) as nbTicketNum_espece, sum(iif(V.type_ticket_id = 2 AND Num.id IS NOT NULL, V.nombre, 0)) as nbTicketNum_flztmny from  (select V.* from Vente_Ticket V JOIN (select distinct vente_ticket_id from Ticket) T ON V.id = T.vente_ticket_id) V  LEFT JOIN Courses C ON (C.id = V.course_id) LEFT JOIN paiementmobilevti Imp ON (V.id = Imp.vente_ticket_id) LEFT JOIN paiementmobilevtn Num ON (V.id = Num.vente_ticket_id) where 1 = 1 and ('" + mission_detail_id + "' = '' OR C.mission_details_id = '" + mission_detail_id + "') and ('" + course_id + "' = '' OR V.course_id = '" + course_id + "') and ('" + agent_id + "' = '' OR user_id_vendeur = '" + agent_id + "') and ('" + mission_kiosque_detail_id + "' = '' OR V.mission_kiosque_detail_id = '" + mission_kiosque_detail_id + "') group by user_id_vendeur;";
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
                                agent_id = rd["agent_id"].ToString().Trim(),
                                nbTicketImp_espece = rd["nbTicketImp_espece"].ToString().Trim(),
                                nbTicketImp_flzmny = rd["nbTicketImp_flzmny"].ToString().Trim(),
                                nbTicketNum_espece = rd["nbTicketNum_espece"].ToString().Trim(),
                                nbTicketNum_flztmny = rd["nbTicketNum_flztmny"].ToString().Trim(),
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