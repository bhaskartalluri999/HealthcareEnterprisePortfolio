import { FormEvent, useEffect, useState } from "react";

type Claim = {
  claimId: number; claimNumber: string; memberId: number; providerId: number;
  claimDate: string; claimStatus: string; billedAmount: number; paidAmount: number;
};

const API = import.meta.env.VITE_API_BASE_URL ?? "https://localhost:7001";

export default function App() {
  const [memberId, setMemberId] = useState("");
  const [claims, setClaims] = useState<Claim[]>([]);
  const [status, setStatus] = useState("Loading claims…");
  const [loading, setLoading] = useState(false);

  async function loadClaims(event?: FormEvent) {
    event?.preventDefault();
    setLoading(true);
    setStatus("Loading claims…");
    try {
      const query = memberId ? `?memberId=${encodeURIComponent(memberId)}` : "";
      const response = await fetch(`${API}/api/claims${query}`);
      if (!response.ok) throw new Error(`API returned ${response.status}`);
      const data: Claim[] = await response.json();
      setClaims(data);
      setStatus(`${data.length} claim(s) found.`);
    } catch (error) {
      setStatus(`Unable to load claims. Check that the API is running. ${String(error)}`);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => { void loadClaims(); }, []);

  return (
    <div className="app-shell">
      <a className="skip-link" href="#main">Skip to main content</a>
      <header className="site-header">
        <div>
          <p className="eyebrow">PORTFOLIO DEMONSTRATION</p>
          <h1>Healthcare Claims</h1>
        </div>
        <span className="environment">Synthetic data</span>
      </header>

      <nav aria-label="Primary navigation">
        <a href="#main" aria-current="page">Claims dashboard</a>
        <a href="#accessibility">Accessibility notes</a>
      </nav>

      <main id="main">
        <section aria-labelledby="search-title" className="panel">
          <h2 id="search-title">Find claims</h2>
          <form onSubmit={loadClaims} className="search-form">
            <div className="field">
              <label htmlFor="memberId">Member ID (optional)</label>
              <input id="memberId" name="memberId" inputMode="numeric"
                value={memberId} onChange={e => setMemberId(e.target.value)}
                aria-describedby="member-help" />
              <p id="member-help" className="hint">Leave blank to display all available demo claims.</p>
            </div>
            <button type="submit" disabled={loading}>{loading ? "Searching…" : "Search claims"}</button>
          </form>
          <p role="status" aria-live="polite">{status}</p>
        </section>

        <section aria-labelledby="results-title" className="panel">
          <h2 id="results-title">Claim results</h2>
          <div className="table-wrap">
            <table>
              <caption>Claims returned by the demonstration API</caption>
              <thead><tr>
                <th scope="col">Claim number</th><th scope="col">Member ID</th>
                <th scope="col">Date</th><th scope="col">Status</th>
                <th scope="col">Billed</th><th scope="col">Paid</th>
              </tr></thead>
              <tbody>
                {claims.map(claim => <tr key={claim.claimId}>
                  <td>{claim.claimNumber}</td><td>{claim.memberId}</td>
                  <td>{new Date(claim.claimDate).toLocaleDateString()}</td>
                  <td><span className={`status status-${claim.claimStatus.toLowerCase()}`}>{claim.claimStatus}</span></td>
                  <td>{claim.billedAmount.toLocaleString(undefined, { style: "currency", currency: "USD" })}</td>
                  <td>{claim.paidAmount.toLocaleString(undefined, { style: "currency", currency: "USD" })}</td>
                </tr>)}
                {claims.length === 0 && <tr><td colSpan={6}>No claims to display.</td></tr>}
              </tbody>
            </table>
          </div>
        </section>

        <section id="accessibility" aria-labelledby="accessibility-title" className="panel">
          <h2 id="accessibility-title">Accessibility features</h2>
          <ul>
            <li>Semantic landmarks, headings, labels, and table captions.</li>
            <li>Skip link, keyboard-operable form controls, and visible focus outlines.</li>
            <li>Status updates announced through an aria-live region.</li>
            <li>Status text is not conveyed by color alone.</li>
          </ul>
          <p>See the repository accessibility test plan before making a conformance claim.</p>
        </section>
      </main>
      <footer>Demo only · No real member or patient information</footer>
    </div>
  );
}
