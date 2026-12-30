class Dyff < Formula
  desc "Diff tool for YAML files, and sometimes JSON"
  homepage "https://github.com/homeport/dyff"
  url "https://github.com/homeport/dyff/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "c384d74899860968039f8cabcbaf5b57f819a4b998a5e38abe65a9fb6e547027"
  license "MIT"
  head "https://github.com/homeport/dyff.git", branch: "main"

  bottle do
    manifest_sha256 "fae00b8c838ceb4c5be424994908cc008562195a650841e6187a01328330ea1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e53ee80d8b701ce3a671dd61437d8ee3a7482f112b361b4e4d998de4f1d00fd0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e53ee80d8b701ce3a671dd61437d8ee3a7482f112b361b4e4d998de4f1d00fd0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e53ee80d8b701ce3a671dd61437d8ee3a7482f112b361b4e4d998de4f1d00fd0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f8b41546675f9ff78ee420dedf7d82716c5e7a49afdc266dae37fd8a011319ca"
    sha256 cellar: :any,                 x86_64_linux:      "995c0e29d9d57b33ecfcd7d55e3a9f887ce2ec9a3d571006f62a1f38feb352f9"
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
