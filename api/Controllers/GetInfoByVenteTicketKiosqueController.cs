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
    public class GetInfoByVenteTicketKiosqueController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class TicketInfo
        {
            public string type_ligne { get; set; }
            public string nbTicketImp_espece { get; set; }
            public string nbTicketImp_flzmny { get; set; }
            public string nbTicketNum_espece { get; set; }
            public string nbTicketNum_flztmny { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string mission_kiosque_id, string kiosquier_id, [FromBody]string value)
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
                    if(kiosquier_id!=null)
                    {
                        cmd.CommandText = "select type_ligne_id as type_ligne, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NULL, V.nombre, 0)) as nbTicketImp_espece, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NOT NULL, V.nombre, 0)) as nbTicketImp_flzmny, sum(iif(V.type_ticket_id = 2 AND Num.id IS NULL, V.nombre, 0)) as nbTicketNum_espece, sum(iif(V.type_ticket_id = 2 AND Num.id IS NOT NULL, V.nombre, 0)) as nbTicketNum_flztmny from Vente_Ticket V LEFT JOIN paiementmobilevti Imp ON (V.id = Imp.vente_ticket_id) LEFT JOIN paiementmobilevtn Num ON (V.id = Num.vente_ticket_id) INNER JOIN Missions_Kiosques_details M ON v.mission_kiosque_detail_id=M.id where M.mission_kiosque_id ='" + mission_kiosque_id + "' and M.kiosquier_id='" + kiosquier_id + "'  group by type_ligne_id;";
                    }
                    else
                    {
                        cmd.CommandText = "select type_ligne_id as type_ligne, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NULL, V.nombre, 0)) as nbTicketImp_espece, sum(iif(V.type_ticket_id = 1 AND Imp.id IS NOT NULL, V.nombre, 0)) as nbTicketImp_flzmny, sum(iif(V.type_ticket_id = 2 AND Num.id IS NULL, V.nombre, 0)) as nbTicketNum_espece, sum(iif(V.type_ticket_id = 2 AND Num.id IS NOT NULL, V.nombre, 0)) as nbTicketNum_flztmny from Vente_Ticket V LEFT JOIN paiementmobilevti Imp ON (V.id = Imp.vente_ticket_id) LEFT JOIN paiementmobilevtn Num ON (V.id = Num.vente_ticket_id) INNER JOIN Missions_Kiosques_details M ON v.mission_kiosque_detail_id=M.id where M.mission_kiosque_id ='" + mission_kiosque_id + "' group by type_ligne_id;";
                    }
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
                                type_ligne = rd["type_ligne"].ToString().Trim(),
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