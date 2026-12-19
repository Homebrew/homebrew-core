class Adrs < Formula
  desc "Architectural Decision Record tool in Rust"
  homepage "https://joshrotenberg.com/adrs/"
  url "https://github.com/joshrotenberg/adrs/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "3cf796ab7fa5bbcffbc48f8662726d4947807cf889a7819d49cb1caa651965a9"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/joshrotenberg/adrs.git", branch: "main"

  bottle do
    manifest_sha256 "1b92f83016c25ed7c8107fb976da324753a47a18cee455ef7ae0debe4c0f694c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "58b518fba3542fa04355255b2aeb49e5911dac4d6e8cfe6c039b47c16a397b97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c922b15fab4461f252b3e4f0e3d9edfbb7b4e14ca55708351921766a1dcacce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "166f904a246ee07207470846786a23bef5dc144ad661019b65635bcc6c8b0c8a"
    sha256 cellar: :any,                 arm64_linux:       "d7047ec8caea05e5d60abbee97ca9423b38c2c756c4806992782595de89dc1aa"
    sha256 cellar: :any,                 x86_64_linux:      "e17a271c1a57c66133fdc502718df49f12e9d504d91a82d23cc0e6b3d5de449e"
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
