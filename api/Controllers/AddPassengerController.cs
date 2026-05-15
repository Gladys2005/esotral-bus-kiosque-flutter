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
    public class AddPassengerController : ApiController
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

        public class PassagerInfo
        {
            public string id { get; set; }
            public string nom { get; set; }
            public string prénoms { get; set; }
            public string type_piece_identite { get; set; }
            public string num_piece_identite { get; set; }
            public string photo_piece { get; set; }
            public string photo_passager { get; set; }
        }

        // POST api/<controller>
        public JsonResult Post(string nom, string prénoms, string type_piece_identite, string num_piece_identite, string photo_piece, string photo_passager ,[FromBody]string value)
        {
            string[] result = new string[3];
            var PassagerInfo = new List<PassagerInfo>();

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
                        cmd.CommandText = "insert into passagers values ('" + nom.Replace("'", "''") + "','" + prénoms.Replace("'", "''") + "','" + type_piece_identite + "','" + num_piece_identite + "','" + photo_piece + "','" + photo_passager + "',getutcdate(),getutcdate()) ";
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                        //Console.WriteLine("Both records are written to database.");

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
                result[0] = "Erreur rencontrée lors de la lecture des données";
                result[1] = ex.ToString();
            }

            using (SqlConnection conn = new SqlConnection(connString))
            {
                conn.Open();
                SqlCommand cmd1 = conn.CreateCommand();
                cmd1.CommandText = "select id,nom,prenoms,type_piece_identite_id,num_piece_identite, photo_piece_identite,photo_passager from passagers where nom='" + nom + "' and prenoms='" + prénoms + "' and type_piece_identite_id='" + type_piece_identite + "' and num_piece_identite='" + num_piece_identite + "' and photo_piece_identite='" + photo_piece + "' and photo_passager='" + photo_passager + "'";
                cmd1.CommandType = System.Data.CommandType.Text;
                cmd1.CommandTimeout = 0;
                SqlDataReader rd1 = cmd1.ExecuteReader();
                if (!rd1.HasRows)
                {
                    //StatusList.Add(new Status { StatusCode = "300", StatusMessage = "Informations incorrectes" });
                }
                else
                {

                    while (rd1.Read())
                    {
                        PassagerInfo.Add(new PassagerInfo { id = rd1["id"].ToString().Trim(), nom = rd1["nom"].ToString().Trim(), prénoms = rd1["prenoms"].ToString().Trim(), type_piece_identite = rd1["type_piece_identite_id"].ToString().Trim(), num_piece_identite = rd1["num_piece_identite"].ToString().Trim(), photo_piece = rd1["photo_piece_identite"].ToString().Trim(), photo_passager = rd1["photo_passager"].ToString().Trim() });
                    }

                }
            }


            return new JsonResult()
            {
                Data = PassagerInfo,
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