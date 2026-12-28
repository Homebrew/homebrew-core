class Cue < Formula
  desc "Validate and define text-based and dynamic configuration"
  homepage "https://cuelang.org/"
  url "https://github.com/cue-lang/cue.git",
      tag:      "v0.18.1",
      revision: "b2415e82bb03a0c2aa857bd7fe414ed975027673"
  license "Apache-2.0"
  head "https://github.com/cue-lang/cue.git", branch: "master"

  bottle do
    manifest_sha256 "0fab2fd9c28f2b4ca705aa84b6c081f3973df202fb69442aa4edd5d57d301b5a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17fe3c2996eca17f20933e2ec16121131968313f6c0a02f05fc6a614ff434a33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "17fe3c2996eca17f20933e2ec16121131968313f6c0a02f05fc6a614ff434a33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17fe3c2996eca17f20933e2ec16121131968313f6c0a02f05fc6a614ff434a33"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e55d99dcec5c5ed9eab2488864dda3caa74dd96af7a7fb423fe18f57946e2eac"
    sha256 cellar: :any,                 x86_64_linux:      "a59153d115f7f3d67c62213f894cfa801fe376887260788fcc69d36dfa5fd60f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/cue"

    generate_completions_from_executable(bin/"cue", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"ranges.yml").write <<~YAML
      min: 5
      max: 10
      ---
      min: 10
      max: 5
    YAML

    (testpath/"check.cue").write <<~CUE
      min?: *0 | number    // 0 if undefined
      max?: number & >min  // must be strictly greater than min if defined.
    CUE

    expected = <<~EOS
      max: invalid value 5 (out of bound >10):
          ./check.cue:2:16
          ./ranges.yml:5:6
    EOS

    assert_equal expected, shell_output("#{bin}/cue vet ranges.yml check.cue 2>&1", 1)

    assert_match version.to_s, shell_output("#{bin}/cue version")
  end
end
