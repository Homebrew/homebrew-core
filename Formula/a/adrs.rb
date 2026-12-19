class Adrs < Formula
  desc "Architectural Decision Record tool in Rust"
  homepage "https://joshrotenberg.com/adrs/"
  url "https://github.com/joshrotenberg/adrs/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "3cf796ab7fa5bbcffbc48f8662726d4947807cf889a7819d49cb1caa651965a9"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/joshrotenberg/adrs.git", branch: "main"

  bottle do
    manifest_sha256 "24eba1886d45c3f3a528c41745942c511652141e4efeed5511fbb1afa0e8c76e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ce658811de6043539cb4102a4a920dd03002a9b5c34276d4326aaac3674fbee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3ced402add0df0aa242d05bba79cb114228ac4651043e2dd91799912090788d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ee657a23a9c12fb19d2b7e288bd3d9bcd066a1444e0147242286e1b0cc40bd4"
    sha256 cellar: :any,                 arm64_linux:       "97af8e0cffba418ed3c7335a671e8acc9f5e8867c29ab3a4eefd5da73fbeb8e3"
    sha256 cellar: :any,                 x86_64_linux:      "48f05dc9446b6eacd43740a2d50af2f57553c96fdb8314c9caaf4b59d018f084"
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
