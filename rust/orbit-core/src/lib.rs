//! Pure helpers; no VPN transport or FFI integration yet.
pub fn median_latency_ms(samples: &[u32]) -> Option<u32> {
    if samples.is_empty() { return None; }
    let mut sorted = samples.to_vec();
    sorted.sort_unstable();
    let mid = sorted.len() / 2;
    Some(if sorted.len() % 2 == 0 {
        ((u64::from(sorted[mid-1]) + u64::from(sorted[mid])) / 2) as u32
    } else { sorted[mid] })
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test] fn empty() { assert_eq!(median_latency_ms(&[]), None); }
    #[test] fn odd() { assert_eq!(median_latency_ms(&[30,10,20]), Some(20)); }
    #[test] fn even() { assert_eq!(median_latency_ms(&[10,30]), Some(20)); }
    #[test] fn overflow() { assert_eq!(median_latency_ms(&[u32::MAX,u32::MAX]), Some(u32::MAX)); }
}
