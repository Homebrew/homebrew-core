class Dyff < Formula
  desc "Diff tool for YAML files, and sometimes JSON"
  homepage "https://github.com/homeport/dyff"
  url "https://github.com/homeport/dyff/archive/refs/tags/v1.13.1.tar.gz"
  sha256 "3ed6ae6dc2ce446d4d639e48d21598bd9ac6caf8570fea264e68433506f5431c"
  license "MIT"
  head "https://github.com/homeport/dyff.git", branch: "main"

  bottle do
    manifest_sha256 "4a456caca81c580e02e543504c0000d050f4b2a253fb9c4222838bf24c95c1c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fff1665e4059719e604bb6255a357c14cc1f7eac315df93a647fa968c217881b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fff1665e4059719e604bb6255a357c14cc1f7eac315df93a647fa968c217881b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fff1665e4059719e604bb6255a357c14cc1f7eac315df93a647fa968c217881b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ead3dc7d05a054fb96ed4f3378b70bd8c2a59e2e9a689fe08c8e755d60447202"
    sha256 cellar: :any,                 x86_64_linux:      "325838f0415fb9bbabc57e34e9623f6537357b24c052ff6c325fdcae19f75bd0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/homeport/dyff/internal/cmd.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/dyff"

    generate_completions_from_executable(bin/"dyff", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dyff version")

    (testpath/"file1.yaml").write <<~YAML
      name: Alice
      age: 30
    YAML

    (testpath/"file2.yaml").write <<~YAML
      name: Alice
      age: 31
    YAML

    output = shell_output("#{bin}/dyff between file1.yaml file2.yaml")
    assert_match <<~EOS, output
      age
        ± value change
          - 30
          + 31
    EOS
  end
end
