class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.8.0.tar.gz"
  sha256 "6117f50e35f123e16b8b22ab175df117408bae9f5046ded9ed4a8f6b839892dc"
  license "Apache-2.0"
  head "https://github.com/massdriver-cloud/mass.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "379c79169a02a0f976bfd3e30b753b4bc9e0e22720252ef9b072047b3cf0e7d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9401859d96286a346db2053f80335ccd64d59f5f5a181ebb318d22c74848bfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9401859d96286a346db2053f80335ccd64d59f5f5a181ebb318d22c74848bfa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c9401859d96286a346db2053f80335ccd64d59f5f5a181ebb318d22c74848bfa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b307563c859c909cb894adc1e4408bba3e7d71df02a5499dd121cc7611eac3fa"
    sha256 cellar: :any,                 x86_64_linux:      "40ecd0f89f53e41a7b5e734ed0e81c1401e93279821d008cb408b9dd69a8b144"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/massdriver-cloud/mass/internal/version.version=#{version}
      -X github.com/massdriver-cloud/mass/internal/version.gitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"mass")

    generate_completions_from_executable(bin/"mass", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mass version")

    ENV["MASSDRIVER_ORGANIZATION_ID"] = "homebrew"
    ENV["MASSDRIVER_API_KEY"] = "test"
    output = shell_output("#{bin}/mass bundle build 2>&1", 1)
    assert_match "Error: open massdriver.yaml: no such file or directory", output
  end
end
