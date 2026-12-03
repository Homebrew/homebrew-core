class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.3.2.tar.gz"
  sha256 "f60534c2d804cdcdc169fc592d950d41da8a4bc1455f21f63f089176626eac90"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8870ec4bb8679e048bac31c96fed26613473701491a0ca163464278f662c0b84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a515d596867ff452bca9989c9f6a70fc87a023b9c0c69b6054d272a986ae9004"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bf7f2e903f4fcbdf9bb80a21b24127d8b9dea5efcd26e4a5e2afedfde9ccfab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68753ee42b703c68d92c262b4797ff256ddc1cef8ac0a21c428ec4a1168e8653"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd8c590ebed7a316b754f5a9b7683118b11e294b369cedac6621e57e8f6dab9e"
    sha256 cellar: :any,                 x86_64_linux:      "dc8a392b3d0f0fbb948c082e1d3a1b1c4282139502751123893b4ef7c2273b70"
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
