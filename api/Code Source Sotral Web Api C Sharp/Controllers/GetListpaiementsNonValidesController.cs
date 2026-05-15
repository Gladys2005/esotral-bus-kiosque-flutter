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
    public class GetListpaiementsNonValidesController : ApiController
    {
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        // GET api/<controller>/5
        public string Get(int id)
        {
            return "value";
        }

        public class PointInfo
        {

            public string identifier { get; set; }
            public string montant { get; set; }
            public string numero_phone { get; set; }
            public string date_heure { get; set; }
            public string type_action { get; set; }
            public string type_ligne { get; set; }
            public string nombre_tickets { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string course_id, string agent_id,string mission_kiosque_detail_id, string client_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var PointInfo = new List<PointInfo>();

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            if (course_id != null && agent_id != null)
            {
                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select info_json,montant,phonepayeur,'Vente_tickets_imprimés' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure  from paiementmobilevti where course_id='" + course_id + "' and agent_id='" + agent_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement) union all select info_json,p.montant as montant,phonepayeur,'Paiement_litiges' as type_action, '' as type_ligne, '0' as nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss') as date_heure from paiementmobilelit p inner join litiges l on p.litige_id=l.id where l.course_id='" + course_id + "' and p.heurepaiement is null and info_json not in (select info_json from reclamation_paiement) union all select info_json,montant,phonepayeur,'Vente_tickets_numériques' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure from paiementmobilevtn where course_id='" + course_id + "' and agent_id='" + agent_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement)";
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
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd["info_json"].ToString().Trim(),
                                    montant = rd["montant"].ToString().Trim(),
                                    numero_phone = rd["phonepayeur"].ToString().Trim(),
                                    date_heure = rd["date_heure"].ToString().Trim(),
                                    type_action = rd["type_action"].ToString().Trim(),
                                    type_ligne = rd["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd["nombre"].ToString().Trim(),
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
            }

            if (mission_kiosque_detail_id != null && agent_id != null)
            {
                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select info_json,montant,phonepayeur,'Vente_tickets_imprimés' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure  from paiementmobilevti where mission_kiosque_detail_id='" + mission_kiosque_detail_id + "' and agent_id='" + agent_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement) union all select info_json,montant,phonepayeur,'Vente_tickets_numériques' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure from paiementmobilevtn where mission_kiosque_detail_id='" + mission_kiosque_detail_id + "' and agent_id='" + agent_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement)";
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
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd["info_json"].ToString().Trim(),
                                    montant = rd["montant"].ToString().Trim(),
                                    numero_phone = rd["phonepayeur"].ToString().Trim(),
                                    date_heure = rd["date_heure"].ToString().Trim(),
                                    type_action = rd["type_action"].ToString().Trim(),
                                    type_ligne = rd["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd["nombre"].ToString().Trim(),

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

            }

            if (client_id != null)
            {

                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select info_json,montant,phonepayeur,'Vente_tickets_imprimés' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure  from paiementmobilevti where user_id='" + client_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement) union all select info_json,montant,phonepayeur,'Vente_tickets_numériques' as type_action, type_ligne,nombre,FORMAT(heurepaiement, 'yyyyMMddHHmmss')  as date_heure from paiementmobilevtn where user_id='" + client_id + "' and vente_ticket_id=0 and info_json not in (select info_json from reclamation_paiement)";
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
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd["info_json"].ToString().Trim(),
                                    montant = rd["montant"].ToString().Trim(),
                                    numero_phone = rd["phonepayeur"].ToString().Trim(),
                                    date_heure = rd["date_heure"].ToString().Trim(),
                                    type_action = rd["type_action"].ToString().Trim(),
                                    type_ligne = rd["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd["nombre"].ToString().Trim(),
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
            }



            return new JsonResult()
            {
                Data = PointInfo,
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