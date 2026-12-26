class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.194.0.crate"
  sha256 "ad5d72008c7a2b1050c31353eb8c8b3bf71dcefc77e5a1dd26963566789d4461"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4e6ea928731af31db2ba755c9ea9d5683fe9923b79bb749bd3d713218d5a275f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "750024ec5ceac5f8f35172b14c59aea8a324a144396c3eaa55c855ad9f5c78a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "743c5b4d446d036504615fb3634037b73fbef34ccdea34a9b78ce498778d6d5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fec9630fc422770c049396983aaacffeb8689854d8917903893401916b5e061a"
    sha256 cellar: :any,                 arm64_linux:       "2381edd86f445c667c111d469bfadfc09b5111cc1c45e0c23114543fe1e3480a"
    sha256 cellar: :any,                 x86_64_linux:      "9dbc1ce58d312cad57fa78be1fa743286c6f1930b4b89d9ac3e0bb095fc04efb"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtcode --version")

    ENV["OPENAI_API_KEY"] = "test"
    output = shell_output("#{bin}/vtcode models list --provider openai")
    assert_match "OPENAI", output
  end
end
