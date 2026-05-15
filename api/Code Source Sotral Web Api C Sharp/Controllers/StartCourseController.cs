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
    public class StartCourseController : ApiController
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

        public class Status
        {
            public string StatusCode { get; set; }
            public string StatusMessage { get; set; }
        }

        public class CourseInfo
        {
            public string id { get; set; }
            public string mission_detail_id {get; set; } 
            public string numero_course {get; set; } 
            public string heure_debut {get; set; } 
            public string heure_fin {get; set; } 
            public string point_Dep {get; set; }
            public string point_Arr {get; set; }
            public string suspendue {get; set; }
            public string annulation { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string km, string course_id,string agent_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            var CourseInfo = new List<CourseInfo>();
            string course_num="";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;
            SqlConnection conn0 = new SqlConnection(connString);
            conn0.Open();
            SqlCommand cmd = conn0.CreateCommand();
            SqlTransaction transaction;
            transaction = conn0.BeginTransaction("SampleTransaction");
            cmd.Connection = conn0;
            cmd.Transaction = transaction;
            try
            {
                cmd.CommandText = "update courses set dateheure_debut=getutcdate(),km_dep='" + km + "' where id='" + course_id + "'";
                cmd.ExecuteNonQuery();
                transaction.Commit();
            }
            catch (Exception ex)
            {
                //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                //Console.WriteLine("  Message: {0}", ex.Message);
                try
                {
                    transaction.Rollback();
                }
                catch (Exception ex2)
                {
                    Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                    Console.WriteLine("  Message: {0}", ex2.Message);
                }
            }
            conn0.Close();

            conn0.Open();
            SqlCommand cmd2 = conn0.CreateCommand();
            cmd2.CommandText = "select numero_course from courses where id='" + course_id + "'";
            cmd2.CommandType = System.Data.CommandType.Text;
            cmd2.CommandTimeout = 0;
            SqlDataReader rd1 = cmd2.ExecuteReader();
            if (!rd1.HasRows)
            {
            }
            else
            {

                while (rd1.Read())
                {
                    course_num = rd1["numero_course"].ToString().Trim();
                }

            }
            conn0.Close();

            if(course_num=="1")
            {
                string dateheure_debut = "";
                conn0.Open();
                SqlCommand cmd21 = conn0.CreateCommand();
                cmd21.CommandText = "select dateheure_debut from missions_details where id=(select mission_details_id from courses where id='" + course_id + "')";
                cmd21.CommandType = System.Data.CommandType.Text;
                cmd21.CommandTimeout = 0;
                SqlDataReader rd21 = cmd21.ExecuteReader();
                if (!rd21.HasRows)
                {
                }
                else
                {

                    while (rd21.Read())
                    {
                        dateheure_debut = rd21["dateheure_debut"].ToString().Trim();
                    }
                }
                conn0.Close();


                if (dateheure_debut == "")
                {
                    conn0.Open();
                    transaction = conn0.BeginTransaction("SampleTransaction");
                    cmd.Connection = conn0;
                    cmd.Transaction = transaction;
                    try
                    {
                        cmd.CommandText = "update Missions_details set dateheure_debut=getutcdate() where id=(select mission_details_id from courses where id= '" + course_id + "') and dateheure_debut is null";
                        cmd.ExecuteNonQuery();

                        cmd.CommandText = "Update missions_bus set etat_mission=1,suspendu=null WHERE id= (select mission_bus_id from missions_details where id=(select mission_details_id from courses where id= '" + course_id + "'))";
                        cmd.ExecuteNonQuery();

                        cmd.CommandText = "insert into historique_gestion_missions select mission_bus_id,bus_id,GETUTCDATE(),itineraire,ligne_bus_id,date_creation,id_conducteur,id_controleur,id_billetiste,'Démarrée','" + agent_id + "','Douchette','0'  from Missions_details WHERE mission_bus_id=(select m.id as id from courses c inner join Missions_details mi on c.mission_details_id=mi.id inner join Missions_bus m on mi.mission_bus_id=m.id where c.id='" + course_id + "')";
                        cmd.ExecuteNonQuery();


                        transaction.Commit();
                        //Console.WriteLine("Both records are written to database.");
                        result[0] = "OK";

                    }
                    catch (Exception ex)
                    {
                        //Console.WriteLine("Commit Exception Type: {0}", ex.GetType());
                        //Console.WriteLine("  Message: {0}", ex.Message);
                        try
                        {
                            transaction.Rollback();
                        }
                        catch (Exception ex2)
                        {
                            Console.WriteLine("Rollback Exception Type: {0}", ex2.GetType());
                            Console.WriteLine("  Message: {0}", ex2.Message);
                        }
                    }
                    conn0.Close();
                }
            }


            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    cmd.CommandText = "select  id,mission_details_id,numero_course,point_id_Dep,point_id_Arr,FORMAT(suspendue, 'yyyyMMddHHmmss') as suspendue,FORMAT(annulation, 'yyyyMMddHHmmss') as annulation ,FORMAT(dateheure_debut, 'yyyyMMddHHmmss') as dateheure_debut ,FORMAT(dateheure_fin, 'yyyyMMddHHmmss') as dateheure_fin  from courses where id='" + course_id + "'";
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
                            CourseInfo.Add(new CourseInfo { id = rd["id"].ToString().Trim(), mission_detail_id = rd["mission_details_id"].ToString().Trim(), numero_course = rd["numero_course"].ToString().Trim(), heure_debut = rd["dateheure_debut"].ToString().Trim(), heure_fin = rd["dateheure_fin"].ToString().Trim(), point_Dep = rd["point_id_Dep"].ToString().Trim(), point_Arr = rd["point_id_Arr"].ToString().Trim(), suspendue = rd["suspendue"].ToString().Trim(), annulation = rd["annulation"].ToString().Trim() });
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

            return new JsonResult()
            {
                Data = CourseInfo,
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