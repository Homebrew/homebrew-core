class Ktop < Formula
  desc "Top-like tool for your Kubernetes clusters"
  homepage "https://ktop.app/"
  url "https://github.com/vladimirvivien/ktop/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "c53b1c75a7436c328206cbad4328c883751bb69a7fa3ba497e359776a9770f68"
  license "Apache-2.0"
  head "https://github.com/vladimirvivien/ktop.git", branch: "main"

  bottle do
    manifest_sha256 "fcff257928b409e69f7a71c6fc5e8c342f0a2bb284b6b9e11010f16d72a0f3d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86f455ed9a68d8dee17f59eac8450692148ba3b80b3d6c7a0d41b5f60a8a965c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39d8f3e3970aa74ad522c35da3a7d2270757f5a3d72d54cc5cc2adc0ff9fa438"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61275fa9a4f9bf7e271be5248b65a97cf3c70e7b2695e9845b0ec709379b3a38"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee3db3c4c1e10fbc03db6d8be90f3d161c3ced2a2e4a4ff48579a05f3264aef5"
    sha256 cellar: :any,                 x86_64_linux:      "a65aaaba16b41287ba0ebb7127ae6ea9319149bf2e67f7a330b0f33230bd2006"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/vladimirvivien/ktop/buildinfo.Version=#{version}
      -X github.com/vladimirvivien/ktop/buildinfo.GitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    output = shell_output("#{bin}/ktop --all-namespaces 2>&1", 3)
    assert_match "connection refused", output
  end
end
