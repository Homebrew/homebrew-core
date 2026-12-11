class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "c504689355c37ce78668989394ad9892d27c5f6b83a7b72fbf21b6911dca0211"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f383ed793d1042f5b9b54b128c0f252dcb47d1fabbfdc30da98a2bf228ff2b4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f469513307288cf97979dce9953669982a9741870af6d1e948cbb4d70fab8445"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0b7b86b61bd6bd0b1aae6dddfae3eb0aad808bf94ed9bbec2ad973b259214918"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "773c655f908d9a1f37377d8ee46229dfcbc9052f34bc1e5e336da96ba36a03d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "264403db00e47de43e192d6709e879fd36d4ba7c011ce7faf885d2a5e57650f4"
    sha256 cellar: :any,                 x86_64_linux:      "5ff2659e74d1b76a9eb31a3317444f687ef8cf19bda47f918520f64cf19dbe5d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.version=#{version}
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"rr"), "./cmd/rr"

    generate_completions_from_executable(bin/"rr", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    (testpath/".rr.yaml").write <<~YAML
      # RR configuration version
      version: '3'
      rpc:
        listen: tcp://127.0.0.1:#{port}
    YAML

    output = shell_output("#{bin}/rr jobs list 2>&1", 1)
    assert_match "connect: connection refused", output

    assert_match version.to_s, shell_output("#{bin}/rr --version")
  end
end
