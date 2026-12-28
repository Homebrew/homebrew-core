class Adrs < Formula
  desc "Architectural Decision Record tool in Rust"
  homepage "https://joshrotenberg.com/adrs/"
  url "https://github.com/joshrotenberg/adrs/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "b7ff69f896bc7673c902555003a8dce2b230e5dad2522ef195ab052b7dbaaa8f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/joshrotenberg/adrs.git", branch: "main"

  bottle do
    manifest_sha256 "c23d74c81b22d171d5c9958afa9ddcf74a145e1495259312f828dcf79953a72f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5849a882a678043479420acab69c3c37ea1c6bd1f98b5aa8b0bfd98cbd0ee9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c531799a82ba0088322703aaa0ab437d1842328e71820af9d9c81e9142bc97c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b7afc8aae8a9c57f1e0073ed767c941717a351af9d71e0c4b7a252d2f5c8907"
    sha256 cellar: :any,                 arm64_linux:       "77b3d55ef9b6945259c9861215425a8b80315db6659d2dc38f747c0fd9ee3990"
    sha256 cellar: :any,                 x86_64_linux:      "448672188dca6f81d96f597e08ad5d15544b14818b9abd23c0896ab97750edd6"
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
