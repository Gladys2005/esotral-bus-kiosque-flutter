using Newtonsoft.Json;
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
    public class GetInfoAllBusController : ApiController
    {

        public class CourseInfo
        {
            public string id { get; set; }
            public string mission_bus_detail_id { get; set; }
            public string numero_course { get; set; }
            public string heure_debut { get; set; }
            public string heure_fin { get; set; }
            public string point_Dep { get; set; }
            public string point_Arr { get; set; }
            public string suspendue { get; set; }
            public string annulation { get; set; }
        }
        public class ParcInfo
        {
            public string id { get; set; }
            public string libelle { get; set; }
        }
        public class BusList
        {
            public string id { get; set; }
            public string id_bus { get; set; }
            public string immatriculation { get; set; }
            public string type_bus_id { get; set; }
            public string marque { get; set; }
            public string modele { get; set; }

        }
        public class LastMissionBusInfo
        {
            public string id { get; set; }
            public string mission_bus_id { get; set; }
            public string date_debut_prevue { get; set; }
            public string dateheure_fin { get; set; }
            public string dateheure_debut { get; set; }
            public string id_ligne { get; set; }
            public string num_ligne { get; set; }
            public string id_point_A { get; set; }
            public string ville_point_A { get; set; }
            public string nom_point_A { get; set; }
            public string type_point_A { get; set; }
            public string id_point_B { get; set; }
            public string ville_point_B { get; set; }
            public string nom_point_B { get; set; }
            public string type_point_B { get; set; }
            public string type_ligne { get; set; }
            public string id_param_mission_bus { get; set; }
            public string id_annulation { get; set; }
            public string etat_mission { get; set; }
            public string id_affectation { get; set; }

        }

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

        // POST api/<controller>
        public JsonResult Post(string bus_id, [FromBody]string value)
        {
            string[] result = new string[3];
            //List AllList = new List();
            var BusList = new List<BusList>();
            var LastMissionBusInfo = new List<LastMissionBusInfo>();
            var ParcInfo = new List<ParcInfo>();
            var CourseInfo = new List<CourseInfo>();
            List<object> AllInfoBus = new List<object>();


            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            //GetBus
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select k.id,id_bus, immatriculation,modele,marque,q.libelle as libelle from bus k left outer join type_bus q on k.type_bus_id=q.id where k.id='" + bus_id + "' ORDER BY id ASC";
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
                            BusList.Add(new BusList
                            {
                                id = rd["id"].ToString().Trim(),
                                id_bus = rd["id_bus"].ToString().Trim(),
                                immatriculation = rd["immatriculation"].ToString().Trim(),
                                type_bus_id = rd["libelle"].ToString().Trim(),
                                modele = rd["modele"].ToString().Trim(),
                                marque = rd["marque"].ToString().Trim()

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


            var mission_detail_id = "";
            //GetFirstMissionDetail
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select top 1 m.id_affectation as affectation,m.annulation as id_annulation, m.id_param_mission_bus as id_param_mission_bus, m.etat_mission as etat_mission,Md.id as id,Md.mission_bus_id as mission_bus_id,FORMAT(Md.dateheure_debut, 'yyyyMMddHHmmss') as dateheure_debut,FORMAT(Md.dateheure_fin, 'yyyyMMddHHmmss') as dateheure_fin,  L.id as id_ligne, L.num_ligne, L.point_id_A as id_point_A , A.ville as ville_point_A, A.nom_point AS nom_point_A,L.point_id_B as id_point_B , B.ville as ville_point_B, B.nom_point AS nom_point_B,L.type_ligne_id as type_ligne,A.type_point as type_point_A, B.type_point as type_point_B from missions_details Md join Missions_bus m on md.mission_bus_id=m.id JOIN Ligne_Bus L ON (L.id = Md.ligne_bus_id) JOIN Points A ON (A.id = L.point_id_A) JOIN Points B ON (B.id = L.point_id_B) WHERE bus_id = '" + bus_id + "' and m.nature_mission_id='3' and FORMAT(Md.date_creation, 'yyyyMMdd')=FORMAT(getutcdate(), 'yyyyMMdd') and md.dateheure_fin is null ORDER BY id asc";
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
                            mission_detail_id = rd["id"].ToString().Trim();
                            LastMissionBusInfo.Add(new LastMissionBusInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                mission_bus_id = rd["mission_bus_id"].ToString().Trim(),
                                dateheure_fin = rd["dateheure_fin"].ToString().Trim(),
                                dateheure_debut = rd["dateheure_debut"].ToString().Trim(),
                                date_debut_prevue = rd["dateheure_debut"].ToString().Trim(),
                                id_ligne = rd["id_ligne"].ToString().Trim(),
                                num_ligne = rd["num_ligne"].ToString().Trim(),
                                id_point_A = rd["id_point_A"].ToString().Trim(),
                                ville_point_A = rd["ville_point_A"].ToString().Trim(),
                                nom_point_A = rd["nom_point_A"].ToString().Trim(),
                                type_point_A = rd["type_point_A"].ToString().Trim(),
                                id_point_B = rd["id_point_B"].ToString().Trim(),
                                ville_point_B = rd["ville_point_B"].ToString().Trim(),
                                nom_point_B = rd["nom_point_b"].ToString().Trim(),
                                type_point_B = rd["type_point_B"].ToString().Trim(),
                                type_ligne = rd["type_ligne"].ToString().Trim(),
                                id_param_mission_bus = rd["id_param_mission_bus"].ToString().Trim(),
                                id_annulation = rd["id_annulation"].ToString().Trim(),
                                etat_mission = rd["etat_mission"].ToString().Trim(),
                                 id_affectation = rd["affectation"].ToString().Trim()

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

            //Listparc
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select id, libelle from parc where actif=1";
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
                            ParcInfo.Add(new ParcInfo
                            {
                                id = rd["id"].ToString().Trim(),
                                libelle = rd["libelle"].ToString().Trim(),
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
            // GetFirstCourse
            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    cmd.CommandText = "select  top 1 id, mission_details_id, numero_course, FORMAT(dateheure_debut, 'yyyyMMddHHmmss') as dateheure_debut, FORMAT(dateheure_fin, 'yyyyMMddHHmmss') as dateheure_fin, point_id_Dep, point_id_Arr,FORMAT(suspendue, 'yyyyMMddHHmmss') as suspendue,FORMAT(annulation, 'yyyyMMddHHmmss') as annulation from courses where mission_details_id='" + mission_detail_id + "' and suspendue is null and annulation is null and dateheure_fin is null order by id asc";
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
                            CourseInfo.Add(new CourseInfo { id = rd["id"].ToString().Trim(), mission_bus_detail_id = rd["mission_details_id"].ToString().Trim(), numero_course = rd["numero_course"].ToString().Trim(), heure_debut = rd["dateheure_debut"].ToString().Trim(), heure_fin = rd["dateheure_fin"].ToString().Trim(), point_Dep = rd["point_id_Dep"].ToString().Trim(), point_Arr = rd["point_id_Arr"].ToString().Trim(), suspendue = rd["suspendue"].ToString().Trim(), annulation = rd["annulation"].ToString().Trim() });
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

            AllInfoBus.Add(BusList);
            AllInfoBus.Add(LastMissionBusInfo);
            AllInfoBus.Add(ParcInfo);
            AllInfoBus.Add(CourseInfo);


            return new JsonResult()
            {
                Data = AllInfoBus,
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