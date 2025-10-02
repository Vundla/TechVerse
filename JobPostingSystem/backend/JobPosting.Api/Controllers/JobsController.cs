using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.AspNetCore.Mvc;
using JobPosting.Api.Services;
using JobPosting.Api.Dtos;
using JobPosting.Api.Models;

namespace JobPosting.Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class JobsController : ControllerBase
    {
        private readonly IJobRepository _repo;

        public JobsController(IJobRepository repo)
        {
            _repo = repo;
        }

        [HttpGet]
        public ActionResult<IEnumerable<Job>> GetAll([FromQuery] string type = null, [FromQuery] string location = null)
        {
            if (!string.IsNullOrWhiteSpace(type) || !string.IsNullOrWhiteSpace(location))
            {
                return Ok(_repo.Filter(type, location));
            }
            return Ok(_repo.GetAll());
        }

        [HttpPost]
        public ActionResult<Job> Create([FromBody] CreateJobDto dto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            if (dto.ClosingDate <= DateTime.UtcNow) return BadRequest("Closing date must be in the future.");

            var job = new Job
            {
                Title = dto.Title,
                Description = dto.Description,
                Location = dto.Location,
                Type = dto.Type,
                Company = dto.Company,
                ClosingDate = dto.ClosingDate
            };

            _repo.Add(job);
            return CreatedAtAction(nameof(GetById), new { id = job.Id }, job);
        }

        [HttpGet("{id}")]
        public ActionResult<Job> GetById(Guid id)
        {
            var job = _repo.Get(id);
            if (job == null) return NotFound();
            return Ok(job);
        }

        [HttpDelete("{id}")]
        public IActionResult Delete(Guid id)
        {
            var ok = _repo.Delete(id);
            if (!ok) return NotFound();
            return NoContent();
        }
    }
}
