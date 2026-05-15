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
    public class ListeReclamationsController : ApiController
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
            public string dateheure { get; set; }
            public string type_action { get; set; }
            public string type_ligne { get; set; }
            public string nombre_tickets { get; set; }
            public string date_heure_verification { get; set; }
            public string dateheure_SOS { get; set; }
            public string reference_paiement { get; set; }

        }

        // POST api/<controller>
        public JsonResult Post(string course_id, string agent_id, string mission_kiosque_detail_id, string client_id, [FromBody]string value)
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
                        cmd.CommandText = "select ref_paiement,info_json as identifier, phonepayeur as numero_phone, montant as montant,nombre as nombre,'Paiement_litiges' as type_action,'' as type_ligne,FORMAT(datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement where info_json in (select info_json from paiementmobilelit p inner join litiges l on p.litige_id=l.id where l.course_id='" + course_id + "' )";
                        cmd.CommandType = System.Data.CommandType.Text;
                        cmd.CommandTimeout = 0;
                        SqlDataReader rd = cmd.ExecuteReader();
                        if (!rd.HasRows)
                        {

                        }
                        else
                        {

                            while (rd.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd["identifier"].ToString().Trim(),
                                    montant = rd["montant"].ToString().Trim(),
                                    numero_phone = rd["numero_phone"].ToString().Trim(),
                                    dateheure = rd["datepaiement"].ToString().Trim(),
                                    type_action = rd["type_action"].ToString().Trim(),
                                    type_ligne = rd["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd["ref_paiement"].ToString().Trim()
                                });

                            }
                        }
                        conn.Close();



                        conn.Open();
                        SqlCommand cmd1 = conn.CreateCommand();
                        cmd1.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevtn p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevtn where course_id='" + course_id + "' and agent_id='" + agent_id + "')";
                        cmd1.CommandType = System.Data.CommandType.Text;
                        cmd1.CommandTimeout = 0;
                        SqlDataReader rd1 = cmd1.ExecuteReader();
                        if (!rd1.HasRows)
                        {

                        }
                        else
                        {

                            while (rd1.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd1["identifier"].ToString().Trim(),
                                    montant = rd1["montant"].ToString().Trim(),
                                    numero_phone = rd1["numero_phone"].ToString().Trim(),
                                    dateheure = rd1["datepaiement"].ToString().Trim(),
                                    type_action = rd1["type_action"].ToString().Trim(),
                                    type_ligne = rd1["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd1["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd1["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd1["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd1["ref_paiement"].ToString().Trim()

                                });

                            }
                        }
                        conn.Close();


                        conn.Open();
                        SqlCommand cmd2 = conn.CreateCommand();
                        cmd2.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevti p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevti where course_id='" + course_id + "' and agent_id='" + agent_id + "')";
                        cmd2.CommandType = System.Data.CommandType.Text;
                        cmd2.CommandTimeout = 0;
                        SqlDataReader rd2 = cmd2.ExecuteReader();
                        if (!rd2.HasRows)
                        {

                        }
                        else
                        {

                            while (rd2.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd2["identifier"].ToString().Trim(),
                                    montant = rd2["montant"].ToString().Trim(),
                                    numero_phone = rd2["numero_phone"].ToString().Trim(),
                                    dateheure = rd2["datepaiement"].ToString().Trim(),
                                    type_action = rd2["type_action"].ToString().Trim(),
                                    type_ligne = rd2["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd2["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd2["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd2["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd2["ref_paiement"].ToString().Trim()

                                });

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
            }

            if (mission_kiosque_detail_id != null && agent_id != null)
            {
                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {

                        conn.Open();
                        SqlCommand cmd1 = conn.CreateCommand();
                        cmd1.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevtn p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevtn where mission_kiosque_detail_id='" + mission_kiosque_detail_id + "'and agent_id='" + agent_id + "')";
                        cmd1.CommandType = System.Data.CommandType.Text;
                        cmd1.CommandTimeout = 0;
                        SqlDataReader rd1 = cmd1.ExecuteReader();
                        if (!rd1.HasRows)
                        {

                        }
                        else
                        {

                            while (rd1.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd1["identifier"].ToString().Trim(),
                                    montant = rd1["montant"].ToString().Trim(),
                                    numero_phone = rd1["numero_phone"].ToString().Trim(),
                                    dateheure = rd1["datepaiement"].ToString().Trim(),
                                    type_action = rd1["type_action"].ToString().Trim(),
                                    type_ligne = rd1["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd1["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd1["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd1["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd1["ref_paiement"].ToString().Trim()

                                });

                            }
                        }
                        conn.Close();


                        conn.Open();
                        SqlCommand cmd2 = conn.CreateCommand();
                        cmd2.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevti p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevti where mission_kiosque_detail_id='" + mission_kiosque_detail_id + "' and agent_id='" + agent_id + "')";
                        cmd2.CommandType = System.Data.CommandType.Text;
                        cmd2.CommandTimeout = 0;
                        SqlDataReader rd2 = cmd2.ExecuteReader();
                        if (!rd2.HasRows)
                        {

                        }
                        else
                        {

                            while (rd2.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd2["identifier"].ToString().Trim(),
                                    montant = rd2["montant"].ToString().Trim(),
                                    numero_phone = rd2["numero_phone"].ToString().Trim(),
                                    dateheure = rd2["datepaiement"].ToString().Trim(),
                                    type_action = rd2["type_action"].ToString().Trim(),
                                    type_ligne = rd2["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd2["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd2["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd2["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd2["ref_paiement"].ToString().Trim()

                                });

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

            }

            if (client_id != null)
            {

                try
                {
                    using (SqlConnection conn = new SqlConnection(connString))
                    {

                        conn.Open();
                        SqlCommand cmd1 = conn.CreateCommand();
                        cmd1.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevtn p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevtn where user_id='" + client_id + "')";
                        cmd1.CommandType = System.Data.CommandType.Text;
                        cmd1.CommandTimeout = 0;
                        SqlDataReader rd1 = cmd1.ExecuteReader();
                        if (!rd1.HasRows)
                        {

                        }
                        else
                        {

                            while (rd1.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd1["identifier"].ToString().Trim(),
                                    montant = rd1["montant"].ToString().Trim(),
                                    numero_phone = rd1["numero_phone"].ToString().Trim(),
                                    dateheure = rd1["datepaiement"].ToString().Trim(),
                                    type_action = rd1["type_action"].ToString().Trim(),
                                    type_ligne = rd1["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd1["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd1["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd1["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd1["ref_paiement"].ToString().Trim()

                                });

                            }
                        }
                        conn.Close();


                        conn.Open();
                        SqlCommand cmd2 = conn.CreateCommand();
                        cmd2.CommandText = "select ref_paiement,r.info_json as identifier, r.phonepayeur as numero_phone, r.montant as montant,r.nombre as nombre,'Vente_tickets_numériques' as type_action,p.type_ligne as type_ligne,FORMAT(r.datepaiement, 'yyyyMMddHHmmss') as datepaiement,FORMAT(r.datereclamation, 'yyyyMMddHHmmss') as datereclamation, FORMAT(r.datetraitement, 'yyyyMMddHHmmss') as datetraitement from reclamation_paiement r inner join paiementmobilevti p on r.info_json=p.info_json where r.info_json in (select info_json from paiementmobilevti where user_id='" + client_id + "')";
                        cmd2.CommandType = System.Data.CommandType.Text;
                        cmd2.CommandTimeout = 0;
                        SqlDataReader rd2 = cmd2.ExecuteReader();
                        if (!rd2.HasRows)
                        {

                        }
                        else
                        {

                            while (rd2.Read())
                            {
                                PointInfo.Add(new PointInfo
                                {
                                    identifier = rd2["identifier"].ToString().Trim(),
                                    montant = rd2["montant"].ToString().Trim(),
                                    numero_phone = rd2["numero_phone"].ToString().Trim(),
                                    dateheure = rd2["datepaiement"].ToString().Trim(),
                                    type_action = rd2["type_action"].ToString().Trim(),
                                    type_ligne = rd2["type_ligne"].ToString().Trim(),
                                    nombre_tickets = rd2["nombre"].ToString().Trim(),
                                    dateheure_SOS = rd2["datereclamation"].ToString().Trim(),
                                    date_heure_verification = rd2["datetraitement"].ToString().Trim(),
                                    reference_paiement = rd2["ref_paiement"].ToString().Trim()

                                });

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