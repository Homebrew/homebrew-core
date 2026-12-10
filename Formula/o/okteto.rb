class Okteto < Formula
  desc "Build better apps by developing and testing code directly in Kubernetes"
  homepage "https://okteto.com"
  url "https://github.com/okteto/okteto/archive/refs/tags/3.26.0.tar.gz"
  sha256 "b25aa17707bab24b6466ce4ad4b1a8ef8c0da028248ac68ea18e2cbc7febee99"
  license "Apache-2.0"
  head "https://github.com/okteto/okteto.git", branch: "master"

  bottle do
    manifest_sha256 "a28468e60fe180835f624316c8ba456a49e3f972b8de2fdc3a413ef77bd3972b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27e51284aed64995c8f4f0a78b3c4a8737c0d915d412a2fbc083636a930e5170"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e3f6bd7aa19220fc361cd7fe96f7355e36a38fd6389f8686ad75b2cf3564e64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33884722249fec8662fc49f3bd27be7d848e358156bedebff1a2061a8aeca1e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ece6776138908d3a895f0e170309cb90a379f22992cee6115a69482c7ef7d1a1"
    sha256 cellar: :any,                 x86_64_linux:      "e5e2dbbb7b4cfe40d4fff76ea8f94c09f28a5ed2159f484661f7fa53304559a4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/okteto/okteto/pkg/config.VersionString=#{version}"
    tags = "osusergo netgo static_build"
    system "go", "build", *std_go_args(ldflags:, tags:)

    generate_completions_from_executable(bin/"okteto", shell_parameter_format: :cobra)
  end

  test do
    assert_match "okteto version #{version}", shell_output("#{bin}/okteto version")

    assert_match "Your context is not set", shell_output("#{bin}/okteto context list 2>&1", 1)
  end
end
