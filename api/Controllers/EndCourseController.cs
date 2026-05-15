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
    public class EndCourseController : ApiController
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

        // POST api/<controller>
        public JsonResult Post(string course_id, string km, string mission_details_id, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();
            string course_num = "";
            string course_number = "";

            string connString = System.Configuration.ConfigurationManager.ConnectionStrings["SegmentationConnection"].ConnectionString;

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    conn.Open();
                    SqlCommand cmd = conn.CreateCommand();
                    SqlTransaction transaction;
                    transaction = conn.BeginTransaction("SampleTransaction");
                    cmd.Connection = conn;
                    cmd.Transaction = transaction;
                    try
                    {
                        cmd.CommandText = "update courses set dateheure_fin=getutcdate(),km_arr=" + km + " where id='" + course_id + "'";
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                        //Console.WriteLine("Both records are written to database.");
                        StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Update done" });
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
                    conn.Close();

                }
            }
            catch (Exception ex)
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });

            }

            SqlConnection conn0 = new SqlConnection(connString);
            conn0.Open();
            SqlCommand cmd2 = conn0.CreateCommand();
            cmd2.CommandText = "select (select count(*) from courses where mission_details_id='" + mission_details_id + "') as nombre_course, numero_course from courses where id='" + course_id + "'";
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
                    course_number = rd1["nombre_course"].ToString().Trim();
                }

            }
            conn0.Close();

            if (course_num == course_number)
            {   
                SqlConnection conn1 = new SqlConnection(connString);
                conn1.Open();
                SqlCommand cmd = conn1.CreateCommand();
                SqlTransaction transaction;
                transaction = conn1.BeginTransaction("SampleTransaction");
                cmd.Connection = conn1;
                cmd.Transaction = transaction;
                try
                {
                    cmd.CommandText = "update Missions_details set dateheure_fin=getutcdate() where id='" + mission_details_id + "'";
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
                conn1.Close();
            }



            return new JsonResult()
            {
                Data = StatusList,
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