class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.0/pup_3.2.0_source.tar.gz"
  sha256 "f575f73cc998bf660861c7ff77b17f94a5d8f6d63faa7cf86a3349e1938ee15b"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "020ad591c3ce2c039184c141f1a2eb7e510aba2c6b18f4569b26ba1708c197f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce11e5e6efd6c67e215791f5ec0b70fddfaf1564e86dd9efdd5196212e6c0c1f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a8d1383207b39e2e564f5739329cc14bf605075477303a7a9e725d5adae86dd2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ce26a13941d89cb35509826e3d1f3f20d2d5c112f331ccb356087b66b89ee140"
    sha256 cellar: :any,                 arm64_linux:       "0c64a6eebdf2afda7f13f980b0adf52138bca9b55a3dac68603f5f03a9eb467d"
    sha256 cellar: :any,                 x86_64_linux:      "901cc374c9db3a71927444a41606973e947d88c4b72b9df7d130e793af76d708"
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
