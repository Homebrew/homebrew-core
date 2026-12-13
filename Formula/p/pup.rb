class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.2/pup_3.2.2_source.tar.gz"
  sha256 "91e41e357184e12b6a490438e371c7defe74c100dda46b158100a6b042312a4b"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "68b33099e89dd4c4036a285ee03031ec673f95ff96e0e1a61fd87eb2e054fffc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "034fa265cf025d5e7d1109c3217a8b37784fce278a5f6b1d111ad5f0127c0d61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d21223a9672a601f22ce39867944e4a40c25fecf799794e1f72e9fbef9c44025"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02875352f27e820f0dfde28e341d048a0cf216eb341657479396a658dad5b00c"
    sha256 cellar: :any,                 arm64_linux:       "8fd41478297f74c76acc3f9dfac678d4b3870fba5b10b9abb053ada03071fa3a"
    sha256 cellar: :any,                 x86_64_linux:      "afd335c4dbf3804c7902965a67aaa1db37215583fe918b68bba630c5954f329f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
