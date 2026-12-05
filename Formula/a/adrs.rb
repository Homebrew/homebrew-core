class Adrs < Formula
  desc "Architectural Decision Record tool in Rust"
  homepage "https://joshrotenberg.com/adrs/"
  url "https://github.com/joshrotenberg/adrs/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "d84f96d907c5f53531d73e94df3b54f01bffb018402a8029421b4664ebbd4ae4"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/joshrotenberg/adrs.git", branch: "main"

  bottle do
    manifest_sha256 "d49e2eec93d0e14b8d13c124624b9adae867af82aa4a6247e60bf9aad5833a59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1946953f9fdcf2fe54391166cf27b5dfed5970b7d7739b12f110f92c60ccdc8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed364e55ff6c3b5b1b8c1c3eab1c2086c7a3e9c8931320397e275896022ba50b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "789325f8334c823ad2d5171ce06df19c8c33851ef09d66c627cf74230ab1e1db"
    sha256 cellar: :any,                 arm64_linux:       "487af491569c331ab775363a4895905cb2ab831d6ada80c1fa8e229e888b5cc0"
    sha256 cellar: :any,                 x86_64_linux:      "d847871a034c762afb9c91a062f896f2f7e82c5816cbe7116564e1ba37b4839c"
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
