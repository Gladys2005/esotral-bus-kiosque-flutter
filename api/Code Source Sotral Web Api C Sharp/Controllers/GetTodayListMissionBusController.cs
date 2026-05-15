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
    public class GetTodayListMissionBusController : ApiController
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
            public string suspendue { get; set; }
            public string annulation { get; set; }
            public string conducteur { get; set; }
            public string controleur { get; set; }
            public string billetiste { get; set; }
            public string id_param_mission_bus { get; set; }
            public string id_annulation { get; set; }
            public string etat_mission { get; set; }
            public string id_affectation { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string bus_id, [FromBody]string value)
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
                    cmd.CommandText = "select m.id_affectation as affectation,m.annulation as id_annulation, m.id_param_mission_bus as id_param_mission_bus, m.etat_mission as etat_mission,Md.id as id,id_conducteur,id_controleur,id_billetiste,Md.mission_bus_id as mission_bus_id,FORMAT(Md.dateheure_debut, 'yyyyMMddHHmmss') as dateheure_debut,FORMAT(Md.dateheure_fin, 'yyyyMMddHHmmss') as dateheure_fin,  L.id as id_ligne, L.num_ligne, L.point_id_A as id_point_A , A.ville as ville_point_A, A.nom_point AS nom_point_A,L.point_id_B as id_point_B , B.ville as ville_point_B, B.nom_point AS nom_point_B,L.type_ligne_id as type_ligne,A.type_point as type_point_A, B.type_point as type_point_B, m.suspendu as suspendue, '' as annulation from missions_details Md join Missions_bus m on md.mission_bus_id=m.id JOIN Ligne_Bus L ON (L.id = Md.ligne_bus_id) JOIN Points A ON (A.id = L.point_id_A) JOIN Points B ON (B.id = L.point_id_B) WHERE bus_id = '" + bus_id + "' and m.nature_mission_id='3' and year(md.dateheure_debut)=year(getutcdate()) and month(md.dateheure_debut)=month(getutcdate()) and day(md.dateheure_debut)=day(getutcdate()) ORDER BY id desc";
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
                                suspendue = rd["suspendue"].ToString().Trim(),
                                annulation = rd["annulation"].ToString().Trim(),
                                conducteur = rd["id_conducteur"].ToString().Trim(),
                                controleur = rd["id_controleur"].ToString().Trim(),
                                billetiste = rd["id_billetiste"].ToString().Trim(),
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