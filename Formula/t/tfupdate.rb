class Tfupdate < Formula
  desc "Update version constraints in your Terraform configurations"
  homepage "https://github.com/minamijoyo/tfupdate"
  url "https://github.com/minamijoyo/tfupdate/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "787a1aea6093e4a05558c7a94da4a970fe9ee36fdf199456e373a05660e47023"
  license "MIT"
  head "https://github.com/minamijoyo/tfupdate.git", branch: "master"

  bottle do
    manifest_sha256 "fed4332aa563399cc78a6ff81a357390bd5b2c726072ed43f1cdfbd6d3255c2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "62535b40fe781d1be51fb96e30cabf738c8247dbee78d08a7244f6ca9896ac25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "62535b40fe781d1be51fb96e30cabf738c8247dbee78d08a7244f6ca9896ac25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62535b40fe781d1be51fb96e30cabf738c8247dbee78d08a7244f6ca9896ac25"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e1163c0a5bff83a95bf072d13090f8b75943e06657a078e5b8db14ac480dbfb5"
    sha256 cellar: :any,                 x86_64_linux:      "e1ce7c409ca4c852bc2175f06ce877d8d3c8c95bf7df91929824d20f5d0888f6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"provider.tf").write <<~HCL
      provider "aws" {
        version = "2.39.0"
      }
    HCL

    system bin/"tfupdate", "provider", "aws", "-v", "2.40.0", testpath/"provider.tf"
    assert_match "2.40.0", File.read(testpath/"provider.tf")

    assert_match version.to_s, shell_output("#{bin}/tfupdate --version")
  end
end
