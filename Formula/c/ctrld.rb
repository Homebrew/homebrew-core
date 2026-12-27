class Ctrld < Formula
  desc "Highly configurable, multi-protocol DNS forwarding proxy"
  homepage "https://github.com/Control-D-Inc/ctrld"
  url "https://github.com/Control-D-Inc/ctrld/archive/refs/tags/v1.5.13.tar.gz"
  sha256 "5d3f9197c86fe6f7928fccef1373dec52dc1defd65113d017dcb77bebadb00b3"
  license "MIT"

  bottle do
    manifest_sha256 "025502755a1eb812e7c46b153a4366ffab1b38671cee32e90cfdb798ab379ede"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99ac08c21ff89e56559680942f6c619949b513c51430a41f2b897726baa09000"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae56a269c4a6d9e83b561b40c7d22eed8a1b1095f348ed20ab9e5d3128b31ac3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e46ee16162803239c5067903fa5df1956ef52ae2f5c709c118c1e0fcdffe3b97"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c219d4d4546952fdf840c92b65d2b8bba39c3a00accd906f3ba846c36371971e"
    sha256 cellar: :any,                 x86_64_linux:      "13bba30f6b7c92b0b76ced7ac097af7c6cd5d639d7c033d5ea1de378ad210ea1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/Control-D-Inc/ctrld/cmd/cli.version=#{version}
      -X github.com/Control-D-Inc/ctrld/cmd/cli.commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/ctrld"
    generate_completions_from_executable(bin/"ctrld", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ctrld --version")

    output_log = testpath/"output.log"
    with_test_process(bin/"ctrld", "start", [:out, :err] => output_log.to_s) do
      sleep 3
      assert_match "Please relaunch process with admin/root privilege.", output_log.read
    end
  end
end
