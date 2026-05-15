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
    public class GetAmountEspeceByAgentController : ApiController
    {
        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class TicketInfo
        {
            public string agent_id { get; set; }
            public string nbTicketImp { get; set; }
            public string totalMontantTicketImp { get; set; }
            public string nbTicketNum { get; set; }
            public string totalMontantTicketNum { get; set; }
            public string nbPaiementFraude { get; set; }
            public string totalMontantPaiementFraude { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string mission_detail_id, string course_id, string agent_id, string mission_kiosque_detail_id, [FromBody]string value)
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
                    cmd.CommandText = "SELECT agent_id,sum(iif(V.type_ticket_id = 1, V.nb, 0)) as nbTicketImp,sum(iif(V.type_ticket_id = 1, V.m, 0)) as totalMontantTicketImp, sum(iif(V.type_ticket_id = 2, V.nb, 0)) as nbTicketNum, sum(iif(V.type_ticket_id = 2, V.m, 0)) as totalMontantTicketNum, sum(iif(V.type_ticket_id = 3, V.nb, 0))  as nbPaiementFraude, sum(iif(V.type_ticket_id = 3, V.m, 0)) as totalMontantPaiementFraude FROM (SELECT type_ticket_id, user_id_vendeur as agent_id, V.course_id, V.mission_kiosque_detail_id,sum(V.nombre) as nb,sum(convert(int,V.montant)) as m FROM Vente_Ticket V JOIN type_ligne TL ON V.type_ligne_id = TL.id WHERE V.mode_paiement = 'Especes'GROUP BY type_ticket_id, user_id_vendeur, V.course_id, V.mission_kiosque_detail_id UNION SELECT 3 AS type_ticket_id, registerer_id as agent_id, course_id, 0 AS mission_kiosque_detail_id,COUNT(*) nb, sum(convert(int,pp.montant)) AS m FROM litiges lit JOIN partie_payees pp ON lit.id = pp.litige_id LEFT JOIN paiementmobilelit Frd ON Frd.litige_id = lit.id WHERE Frd.id IS NULL GROUP BY registerer_id, course_id) V LEFT JOIN Courses C ON C.id = V.course_id WHERE ('" + mission_kiosque_detail_id + "' = '' OR V.mission_kiosque_detail_id ='" + mission_kiosque_detail_id + "') AND ('" + course_id + "' = '' OR V.course_id ='" + course_id + "') AND ('" + mission_detail_id + "' = '' OR C.mission_details_id = '" + mission_detail_id + "') GROUP BY agent_id;";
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
                                nbTicketImp = rd["nbTicketImp"].ToString().Trim(),
                                totalMontantTicketImp = rd["totalMontantTicketImp"].ToString().Trim(),
                                nbTicketNum = rd["nbTicketNum"].ToString().Trim(),
                                totalMontantTicketNum = rd["totalMontantTicketNum"].ToString().Trim(),
                                nbPaiementFraude = rd["nbPaiementFraude"].ToString().Trim(),
                                totalMontantPaiementFraude = rd["totalMontantPaiementFraude"].ToString().Trim(),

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