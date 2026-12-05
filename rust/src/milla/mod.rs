//! This is the MILLA atmospherics system, a successor to LINDA.
//! MILLA stands for Multi-threaded, Improved, Low-Level Atmospherics
//! (Or it's just a Psychonauts reference.)
//! Some folks have also taken to calling it funnymos, after the author, FunnyMan.
//!
//! MILLA takes the majority of atmos out of BYOND and puts it here, in Rust code.
//! It stores its own model of the air distribution, and BYOND will call in to view and make
//! adjustments, as well as to trigger atmos ticks.
mod api;
#[cfg(test)]
mod chunk_tests;
mod constants;
mod conversion;
mod flux;
#[cfg(test)]
mod group_tests;
mod model;
#[cfg(test)]
mod post_skip_tests;
#[cfg(test)]
mod reaction_table_tests;
mod simulate;
mod statics;
mod tick;
mod vertical;
