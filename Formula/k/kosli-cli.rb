class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.62.2.tar.gz"
  sha256 "e6115c8035391200b9ce13737ebbc71fdf115f5a32a977c569c5d265207e6180"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4a8de29e9cb4cc77fc1c1377667da35e141feb6ac18d53e8e2452d19a0bf7d31"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6189fc0a72f179fe146288e815b1ab50e70f56b24157fbe426a3ba80cbfc4a82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c406e78f1d686c6e94fede2c72803bfc894c047597e8433067715634708cc513"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ddd5be4dce233c9fcf6c777b745b3af0e57b9626201ca965e91fe3abc6384953"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "af3b21774c36e2a9e2d39e92d05a54136f5cc2d09e17b824412a66fedf75b431"
    sha256 cellar: :any,                 x86_64_linux:      "cf5ced1bf66e1a6bf12d16ad223ecf7f829a175e3f5fcf65db67887a8475889c"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
