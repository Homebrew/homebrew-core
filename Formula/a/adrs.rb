class Adrs < Formula
  desc "Architectural Decision Record tool in Rust"
  homepage "https://joshrotenberg.com/adrs/"
  url "https://github.com/joshrotenberg/adrs/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "588de1ccec7eccc77f4a5ae0a2786eb3b02e899a3338aedcb34019c6ec7a3484"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/joshrotenberg/adrs.git", branch: "main"

  bottle do
    manifest_sha256 "1723d872753d7174b17315965ed3e49717f4b3de6191584c0a6c980f5839615b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f63c5b15b9f080a5ffec57446e70437451774e1df285b3bc68457a26136e1ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9036cc073e87dd6ffc0dd9dbad9fe2a4a2d13c80acb9067e1562d0ce71cc3be8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1d3dd6c55accb99438974132dccf1785e8ad1c1513f40229ee5d79a5959aaf9"
    sha256 cellar: :any,                 arm64_linux:       "50001c3b140b213d2361f2c386992eaccfbea34d670ff0a0857e177b2a7e52f5"
    sha256 cellar: :any,                 x86_64_linux:      "0ec91df6ebb55a76b227482ea935299544bb1fa70c1f2b7fd47a73a4a5c14d93"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/adrs")
    generate_completions_from_executable(bin/"adrs", "completions")
  end

  test do
    # Exercise `adrs doctor` as a CI lint gate: it exits 0 for advisory findings
    # and non-zero for structural errors. Drive a sample ADR through the
    # advisory path — ADR014 (advisory: placeholder text left in a fresh template)
    system bin/"adrs", "init", "docs/decisions"

    # init seeds a Nygard-format ADR; drop it so the demo below is MADR-only.
    (testpath/"docs/decisions/0001-record-architecture-decisions.md").unlink

    system bin/"adrs", "new", "--format", "madr", "--no-edit",
           "Use Homebrew for software installation"
    assert_match "ADR014", shell_output("#{bin}/adrs doctor")

    assert_match version.to_s, shell_output("#{bin}/adrs --version")
  end
end
