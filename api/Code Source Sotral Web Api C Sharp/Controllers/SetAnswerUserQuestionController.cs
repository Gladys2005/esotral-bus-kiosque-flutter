using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Http;
using System.Web.Mvc;

namespace SotralWebApi.Controllers
{
    public class SetAnswerUserQuestionController : ApiController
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
        public JsonResult Post(string numero_phone, string question_id,string reponse, [FromBody]string value)
        {
            string[] result = new string[3];
            var StatusList = new List<Status>();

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

                        cmd.CommandText = "delete from QuestionReponse where user_id=(SELECT id FROM users where puce=(select numero_puce from Puces_NFC where numero_phone='" + numero_phone + "'))";
                        cmd.ExecuteNonQuery();
                        cmd.CommandText = "insert into QuestionReponse values ((SELECT id FROM users where puce=(select numero_puce from Puces_NFC where numero_phone='" + numero_phone + "')),'" + question_id + "','" + reponse + "')";
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                        StatusList.Add(new Status { StatusCode = "200", StatusMessage = "Insert done" });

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
                            StatusList.Add(new Status { StatusCode = "400", StatusMessage = "Insert failed" });

                        }
                    }
                    conn.Close();

                }
            }
            catch (Exception ex)
            {
                StatusList.Add(new Status { StatusCode = "400", StatusMessage = ex.ToString() });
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