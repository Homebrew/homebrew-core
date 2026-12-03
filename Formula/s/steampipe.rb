class Steampipe < Formula
  desc "Use SQL to instantly query your cloud services"
  homepage "https://steampipe.io/"
  url "https://github.com/turbot/steampipe/archive/refs/tags/v2.5.5.tar.gz"
  sha256 "6c5d3b7e5b35c99d9f037cf6603048d8b5f6c31b2f7b06e31373a8659344ffdc"
  license "AGPL-3.0-only"
  head "https://github.com/turbot/steampipe.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5d80c316a3e775431d16dbb8a495b411a2992964c33156855d7277ae0c6d6172"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ba851c30e05fe86d390ecbe5bf38ec6f9e1f89305df171c8c5a5ad5ee84d0c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e874f2e0e60262d48afca230db722d9ee2412d50aa1c7b6e2ed6bb29b32193e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e779551d9918c10bb2b8dd6a302cf4df513cb82cd521a6155223d03412ec087c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6049d6ac80bb44bb0482163be3e22ac1c40de0ec8d1b311f29c5a1bb2c12c549"
    sha256 cellar: :any,                 x86_64_linux:      "ef5e3d651efcdb420f5fb4d8133028f1ce7828bac68df8d2251be7246f74a93c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:, tags: "http2legacy")

    generate_completions_from_executable(bin/"steampipe", shell_parameter_format: :cobra)
  end

  test do
    ENV["STEAMPIPE_INSTALL_DIR"] = testpath

    output = shell_output("#{bin}/steampipe service status")
    assert_match "Steampipe service is not installed", output

    assert_match version.to_s, shell_output("#{bin}/steampipe --version")
  end
end
