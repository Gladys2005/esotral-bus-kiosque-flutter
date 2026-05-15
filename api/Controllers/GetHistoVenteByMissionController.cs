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
    public class GetHistoVenteByMissionController : ApiController
    {
        // GET api/<controller>
        public IEnumerable<string> Get()
        {
            return new string[] { "value1", "value2" };
        }

        public class TicketInfo
        {
            public string vente_id { get; set; }
            public string dateheure_vente { get; set; }
            public string tag_id { get; set; }
            public string nom_client { get; set; }
            public string prenoms_client { get; set; }
            public string numero_puce { get; set; }
            public string num_phone_client { get; set; }
            public string num_client_payeur { get; set; }
            public string nombre { get; set; }
            public string type_ligne_id { get; set; }
            public string type_ligne_libelle { get; set; }
            public string mode_paiement { get; set; }
            public string info_json { get; set; }
            public string agent_id { get; set; }
            public string login_agent { get; set; }
            public string nom_agent { get; set; }
            public string prenoms_agent { get; set; }
            public string course_id { get; set; }
            public string mission_kiosque_detail_id { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string mission_kiosque_detail_id, string course_id, string agent_id, string mission_detail_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var TicketInfo = new List<TicketInfo>();
            var num_client_payeur_final ="";
            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {

                using (SqlConnection conn = new SqlConnection(connString))
                {
                    if (course_id != null && agent_id!=null)
                    {                    
                        conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select v.id as vente_id, v.course_id as course_id,FORMAT(v.dateheure_vente, 'yyyyMMddHHmmss') as dateheure_vente, v.mission_kiosque_detail_id as  mission_kiosque_detail_id,v.info_json as info_json, v.mode_paiement as mode_paiement, v.nombre as nombre, v.type_ligne_id as type_ligne_id, t.libelle as type_ligne_libelle, u.id_sotral as login_agent, u.nom as nom_agent, u.prenoms as prenoms_agent,u.id as agent_id, us.nom as nom_client, us.prenoms as prenoms_client, us.puce  as numero_puce, vti.phonepayeur as num_client_payeurvti, vtn.phonepayeur as num_client_payeurvtn,p.tag_id_puce as tag_id,p.numero_phone as num_phone_client  from Vente_Ticket V inner join type_ligne T on v.type_ligne_id =t.id inner join users u on v.user_id_vendeur = u.id inner join Courses c on v.course_id=c.id left join users us on v.client_puce_id = us.id left join Puces_NFC p on us.puce = p.numero_puce left join paiementmobilevti vti on v.info_json=vti.info_json left join paiementmobilevtn vtn on v.info_json=vtn.info_json where v.user_id_vendeur = '" + agent_id + "' and v.course_id='" + course_id + "' and ((vti.id IS NULL AND vtn.id IS NULL) OR vti.vente_ticket_id = V.id OR vtn.vente_ticket_id = V.id);";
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
                            if (rd["num_client_payeurvti"].ToString().Trim() == "")
                            {
                                num_client_payeur_final = rd["num_client_payeurvtn"].ToString().Trim();
                            }
                            else
                            {
                                num_client_payeur_final = rd["num_client_payeurvti"].ToString().Trim();
                            }

                            TicketInfo.Add(new TicketInfo
                            {
                                vente_id = rd["vente_id"].ToString().Trim(),
                                dateheure_vente = rd["dateheure_vente"].ToString().Trim(),
                                tag_id = rd["tag_id"].ToString().Trim(),
                                nom_client = rd["nom_client"].ToString().Trim(),
                                prenoms_client = rd["prenoms_client"].ToString().Trim(),
                                numero_puce = rd["numero_puce"].ToString().Trim(),
                                num_phone_client = rd["num_phone_client"].ToString().Trim(),
                                num_client_payeur = num_client_payeur_final,
                                nombre = rd["nombre"].ToString().Trim(),
                                type_ligne_id = rd["type_ligne_id"].ToString().Trim(),
                                type_ligne_libelle = rd["type_ligne_libelle"].ToString().Trim(),
                                mode_paiement = rd["mode_paiement"].ToString().Trim(),
                                info_json = rd["info_json"].ToString().Trim(),
                                agent_id = rd["agent_id"].ToString().Trim(),
                                login_agent = rd["login_agent"].ToString().Trim(),
                                nom_agent = rd["nom_agent"].ToString().Trim(),
                                prenoms_agent = rd["prenoms_agent"].ToString().Trim(),
                                course_id = rd["course_id"].ToString().Trim(),
                                mission_kiosque_detail_id = rd["mission_kiosque_detail_id"].ToString().Trim(),
                            });

                        }
                        conn.Close();

 }
                    }
                    if (mission_detail_id != null && agent_id != null)
                    {
                        conn.Open();
                        SqlCommand cmd = conn.CreateCommand();
                        cmd.CommandText = "select v.id as vente_id, v.course_id as course_id,FORMAT(v.dateheure_vente, 'yyyyMMddHHmmss') as dateheure_vente, v.mission_kiosque_detail_id as  mission_kiosque_detail_id,v.info_json as info_json, v.mode_paiement as mode_paiement, v.nombre as nombre, v.type_ligne_id as type_ligne_id, t.libelle as type_ligne_libelle, u.id_sotral as login_agent, u.nom as nom_agent, u.prenoms as prenoms_agent,u.id as agent_id, us.nom as nom_client, us.prenoms as prenoms_client, us.puce  as numero_puce, vti.phonepayeur as num_client_payeurvti, vtn.phonepayeur as num_client_payeurvtn,p.tag_id_puce as tag_id,p.numero_phone as num_phone_client  from Vente_Ticket V inner join type_ligne T on v.type_ligne_id =t.id inner join users u on v.user_id_vendeur = u.id inner join Courses c on v.course_id=c.id left join users us on v.client_puce_id = us.id left join Puces_NFC p on us.puce = p.numero_puce left join paiementmobilevti vti on v.info_json=vti.info_json left join paiementmobilevtn vtn on v.info_json=vtn.info_json where v.user_id_vendeur = '" + agent_id + "' and c.mission_details_id='" + mission_detail_id + "' and ((vti.id IS NULL AND vtn.id IS NULL) OR vti.vente_ticket_id = V.id OR vtn.vente_ticket_id = V.id);";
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
                                if (rd["num_client_payeurvti"].ToString().Trim() == "")
                                {
                                    num_client_payeur_final = rd["num_client_payeurvtn"].ToString().Trim();
                                }
                                else
                                {
                                    num_client_payeur_final = rd["num_client_payeurvti"].ToString().Trim();
                                }

                                TicketInfo.Add(new TicketInfo
                                {
                                    vente_id = rd["vente_id"].ToString().Trim(),
                                    dateheure_vente = rd["dateheure_vente"].ToString().Trim(),
                                    tag_id = rd["tag_id"].ToString().Trim(),
                                    nom_client = rd["nom_client"].ToString().Trim(),
                                    prenoms_client = rd["prenoms_client"].ToString().Trim(),
                                    numero_puce = rd["numero_puce"].ToString().Trim(),
                                    num_phone_client = rd["num_phone_client"].ToString().Trim(),
                                    num_client_payeur = num_client_payeur_final,
                                    nombre = rd["nombre"].ToString().Trim(),
                                    type_ligne_id = rd["type_ligne_id"].ToString().Trim(),
                                    type_ligne_libelle = rd["type_ligne_libelle"].ToString().Trim(),
                                    mode_paiement = rd["mode_paiement"].ToString().Trim(),
                                    info_json = rd["info_json"].ToString().Trim(),
                                    agent_id = rd["agent_id"].ToString().Trim(),
                                    login_agent = rd["login_agent"].ToString().Trim(),
                                    nom_agent = rd["nom_agent"].ToString().Trim(),
                                    prenoms_agent = rd["prenoms_agent"].ToString().Trim(),
                                    course_id = rd["course_id"].ToString().Trim(),
                                    mission_kiosque_detail_id = rd["mission_kiosque_detail_id"].ToString().Trim(),
                                });

                            }
                            conn.Close();

                        }
                    }


                    if (mission_kiosque_detail_id != null && agent_id != null)
                    { 
                     conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select v.id as vente_id,v.course_id as course_id,FORMAT(v.dateheure_vente, 'yyyyMMddHHmmss') as dateheure_vente, v.mission_kiosque_detail_id as  mission_kiosque_detail_id,v.info_json as info_json, v.mode_paiement as mode_paiement, v.nombre as nombre, v.type_ligne_id as type_ligne_id, t.libelle as type_ligne_libelle, u.id_sotral as login_agent, u.nom as nom_agent, u.prenoms as prenoms_agent,u.id as agent_id, us.nom as nom_client, us.prenoms as prenoms_client, us.puce as numero_puce, vti.phonepayeur as num_client_payeurvti, vtn.phonepayeur as num_client_payeurvtn,p.tag_id_puce as tag_id,p.numero_phone as num_phone_client  from Vente_Ticket V inner join type_ligne T on v.type_ligne_id =t.id inner join users u on v.user_id_vendeur = u.id left join users us on v.client_puce_id = us.id left join Puces_NFC p on us.puce = p.numero_puce left join paiementmobilevti vti on v.info_json=vti.info_json left join paiementmobilevtn vtn on v.info_json=vtn.info_json where v.user_id_vendeur = '" + agent_id + "' and V.mission_kiosque_detail_id='" + mission_kiosque_detail_id + "' and ((vti.id IS NULL AND vtn.id IS NULL) OR vti.vente_ticket_id = V.id OR vtn.vente_ticket_id = V.id);";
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
                                if(rd["num_client_payeurvti"].ToString().Trim()=="")
                                {                                
                                    num_client_payeur_final = rd["num_client_payeurvtn"].ToString().Trim();
                                }
                                else
                                {                                
                                    num_client_payeur_final = rd["num_client_payeurvti"].ToString().Trim();
                                }

                            TicketInfo.Add(new TicketInfo
                            {
                                vente_id = rd["vente_id"].ToString().Trim(),
                                dateheure_vente = rd["dateheure_vente"].ToString().Trim(),
                                tag_id = rd["tag_id"].ToString().Trim(),
                                nom_client = rd["nom_client"].ToString().Trim(),
                                prenoms_client = rd["prenoms_client"].ToString().Trim(),
                                numero_puce = rd["numero_puce"].ToString().Trim(),
                                num_phone_client = rd["num_phone_client"].ToString().Trim(),
                                num_client_payeur = num_client_payeur_final,
                                nombre = rd["nombre"].ToString().Trim(),
                                type_ligne_id = rd["type_ligne_id"].ToString().Trim(),
                                type_ligne_libelle = rd["type_ligne_libelle"].ToString().Trim(),
                                mode_paiement = rd["mode_paiement"].ToString().Trim(),
                                info_json = rd["info_json"].ToString().Trim(),
                                agent_id = rd["agent_id"].ToString().Trim(),
                                login_agent = rd["login_agent"].ToString().Trim(),
                                nom_agent = rd["nom_agent"].ToString().Trim(),
                                prenoms_agent = rd["prenoms_agent"].ToString().Trim(),
                                course_id = rd["course_id"].ToString().Trim(),
                                mission_kiosque_detail_id = rd["mission_kiosque_detail_id"].ToString().Trim(),
                            });

                        }
                        conn.Close();

 }}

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