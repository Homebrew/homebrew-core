class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.5.1.tar.gz"
  sha256 "6ab82ccd5eff04fa669dcb0d887bb2bf2f89ae96b270a16801e0b5196bcf859a"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9b7d9d342751df5ecf01a521a903c5584b2646adfc7475e000cf0d752a2e9cd9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "54d0417b2a2f90a23ac333c3ba4003cefff489d11361fa59bc27248b98d4e210"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7fccddf2747bf7c4a49df430c680c2ad61dec019cb497ac1da559921ac5269b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88bb53ad61682ddef7a4cd780cce6c15188dd70969a9ad0888052b3e36746e6b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79e4ce5eb37e624791b93a0f4414cec0406857f96df57ea527269d911117a748"
    sha256 cellar: :any,                 x86_64_linux:      "2973aee66c78f6d07fba65e9aa9c5078e1ed8d9a1acb71bfec4195e1ce82f10e"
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
