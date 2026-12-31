class Pvetui < Formula
  desc "Terminal UI for Proxmox VE"
  homepage "https://pvetui.org"
  url "https://github.com/devnullvoid/pvetui/releases/download/v1.4.7/pvetui_1.4.7_source.tar.gz"
  sha256 "97328b453f1d33aa3ee052373743028f5c263e32293560b1fbd4bea5e71fdb63"
  license "MIT"
  head "https://github.com/devnullvoid/pvetui.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "932f2d069b363a0e87fdc0b66c738d6765f06f30d8b23c0a5da0ddaf8133c85a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ac4e571860aaa78c4ab07062e488dfd865568bc3037d0f4027ee9be45a30f2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ac4e571860aaa78c4ab07062e488dfd865568bc3037d0f4027ee9be45a30f2c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ac4e571860aaa78c4ab07062e488dfd865568bc3037d0f4027ee9be45a30f2c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c70dfa0606418a01fe0bc172dd9a7714336f68345e1316c3d05143531c0f10b4"
    sha256 cellar: :any,                 x86_64_linux:      "b9343e2050ea2c07e531b5bf6aad08a980b5ac3a461bcae447cdcb8cb04a2833"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/devnullvoid/pvetui/internal/version.version=#{version}
      -X github.com/devnullvoid/pvetui/internal/version.commit=#{tap.user}
      -X github.com/devnullvoid/pvetui/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pvetui"
    generate_completions_from_executable(bin/"pvetui", shell_parameter_format: :cobra)
  end

  test do
    assert_match "It looks like this is your first time running pvetui.", pipe_output(bin/"pvetui", "n")
    assert_match version.to_s, shell_output("#{bin}/pvetui --version")
  end
end
