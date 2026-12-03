class Istioctl < Formula
  desc "Istio configuration command-line utility"
  homepage "https://istio.io/"
  url "https://github.com/istio/istio/archive/refs/tags/1.32.1.tar.gz"
  sha256 "b7c0081986e782c44fc920d05eb3eb07809a8c61368e67f987d6982bcf21befb"
  license "Apache-2.0"
  head "https://github.com/istio/istio.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9cdabd1ac4cac78261e9ad5c6064456ba9ed3c07e61fdb961645c9ae7d856c6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35cb39e61dffd9282fc96b8c343b7d0660bdb855bd13e0972931efc091720dd7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3b07d1f30fc7af6d7b18eda32c80eb6fa2be05fd25502d59bafe8bcc379041d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ea623f64c327ac1b6e27f30e218213770577587a071b438687e7ec5351040e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5d2d955ac59c377d17b6738488b871041afbc371c5f9a8732b2c9d5443946c2"
    sha256 cellar: :any,                 x86_64_linux:      "936d12368c8536b6d81542e9b5de578b085c17ebd820cc86126be96298c58d73"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X istio.io/istio/pkg/version.buildVersion=#{version}
      -X istio.io/istio/pkg/version.buildGitRevision=#{tap.user}
      -X istio.io/istio/pkg/version.buildStatus=#{tap.user}
      -X istio.io/istio/pkg/version.buildTag=#{version}
      -X istio.io/istio/pkg/version.buildHub=docker.io/istio
    ]
    system "go", "build", *std_go_args(ldflags:), "./istioctl/cmd/istioctl"

    generate_completions_from_executable(bin/"istioctl", shell_parameter_format: :cobra)
    system bin/"istioctl", "collateral", "--man"
    man1.install Dir["*.1"]
  end

  test do
    assert_equal "client version: #{version}", shell_output("#{bin}/istioctl version --remote=false").strip
  end
end
