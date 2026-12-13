class Benthos < Formula
  desc "Stream processor for mundane tasks written in Go"
  homepage "https://github.com/redpanda-data/benthos"
  url "https://github.com/redpanda-data/benthos/archive/refs/tags/v4.86.0.tar.gz"
  sha256 "68e225135c896af564005a9bf6204c3d163cc8e818cf413c70df23ea68251c1d"
  license "MIT"
  head "https://github.com/redpanda-data/benthos.git", branch: "main"

  bottle do
    manifest_sha256 "ff903ff7220483e5894e000ce2de0e749597a8de5938b5a200058948be727442"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "093059e75c05e2968704bb56e92ac6dc98cdd56d924be9ab25902009e71f7404"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "093059e75c05e2968704bb56e92ac6dc98cdd56d924be9ab25902009e71f7404"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "093059e75c05e2968704bb56e92ac6dc98cdd56d924be9ab25902009e71f7404"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ec495093828b947a227669087e333aa0b463b7e7aeb0bec803002b6799f8d0ef"
    sha256 cellar: :any,                 x86_64_linux:      "487f75389609ef6c7e3638939e850d83af5476a0141c644fad970b6491d329f9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/benthos"
  end

  test do
    (testpath/"sample.txt").write <<~EOS
      QmVudGhvcyByb2NrcyE=
    EOS

    (testpath/"test_pipeline.yaml").write <<~YAML
      ---
      logger:
        level: ERROR
      input:
        file:
          paths: [ ./sample.txt ]
      pipeline:
        threads: 1
        processors:
         - bloblang: 'root = content().decode("base64")'
      output:
        stdout: {}
    YAML
    output = shell_output("#{bin}/benthos -c test_pipeline.yaml")
    assert_match "Benthos rocks!", output.strip
  end
end
