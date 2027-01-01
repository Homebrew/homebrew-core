class Dyff < Formula
  desc "Diff tool for YAML files, and sometimes JSON"
  homepage "https://github.com/homeport/dyff"
  url "https://github.com/homeport/dyff/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "0ce25c8c64bd7b94191cd5c91185f2c2401b85d1a887999958f1fe639edfd78a"
  license "MIT"
  head "https://github.com/homeport/dyff.git", branch: "main"

  bottle do
    manifest_sha256 "cb1fe0aa9820ecb7494f3399b8ffed64b6473badc7de88937a09700eadacc464"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9a4cb140717ee60fea1a3a2dabc3e2a2d78e5ed18125a6d297c5418fabfc32d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9a4cb140717ee60fea1a3a2dabc3e2a2d78e5ed18125a6d297c5418fabfc32d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c9a4cb140717ee60fea1a3a2dabc3e2a2d78e5ed18125a6d297c5418fabfc32d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1933d5894253384975c5d4d72f8aa4a84b8e25afd98751cceb0b231fd924c9ef"
    sha256 cellar: :any,                 x86_64_linux:      "802cc9662b024dd571e08556e2c44744897fce4d2b01569111607bdc1985d063"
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
