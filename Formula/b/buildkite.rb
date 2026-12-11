class Buildkite < Formula
  desc "Work with Buildkite from the command-line"
  homepage "https://github.com/buildkite/cli"
  url "https://github.com/buildkite/cli/archive/refs/tags/v3.75.0.tar.gz"
  sha256 "c53961ec6bbe509f10aa41e227a57296602859fa81f31c5700a54c7069206dac"
  license "MIT"
  head "https://github.com/buildkite/cli.git", branch: "main"

  bottle do
    manifest_sha256 "44cd731af574b47beac27e733cec088a97c6d8d16ada16ff5ff441d06d7c40e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f11806a0bb431f3b423ca4dc21de6cee29815fc55ced9b6cc1c2b608b84f9da8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f11806a0bb431f3b423ca4dc21de6cee29815fc55ced9b6cc1c2b608b84f9da8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f11806a0bb431f3b423ca4dc21de6cee29815fc55ced9b6cc1c2b608b84f9da8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f0abde931c9911350a2543cbcff694be606d24217af72d3c980b811312bce961"
    sha256 cellar: :any,                 x86_64_linux:      "d1d7960116c0dab0b6c4678c5bd023b720317e7450d5a1d47051d21bb1dc064d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/buildkite/cli/v3/cmd/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/buildkite --version")

    system bin/"buildkite", "config", "set", "output_format", "yaml", "--local"
    assert_equal "yaml", shell_output("#{bin}/buildkite config get output_format").strip
  end
end
