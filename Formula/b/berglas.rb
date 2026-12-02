class Berglas < Formula
  desc "Tool for managing secrets on Google Cloud"
  homepage "https://github.com/GoogleCloudPlatform/berglas"
  url "https://github.com/GoogleCloudPlatform/berglas/archive/refs/tags/v2.0.21.tar.gz"
  sha256 "0c5405b23949d99e7620eff94b943cf5fae7d2c6025367cf8ed3fdb006647a3f"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/berglas.git", branch: "main"

  bottle do
    manifest_sha256 "a1ff60bc164b44dccf3444c9aac2f18c5c6577fa758f9792672a88dd7b61a131"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "376253482aa1ee139666b0098a8e70b12f5102442a295e730b76ac1566978978"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "376253482aa1ee139666b0098a8e70b12f5102442a295e730b76ac1566978978"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "376253482aa1ee139666b0098a8e70b12f5102442a295e730b76ac1566978978"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "430126697547fb12d4813e9f075e0c4305337e54f2bcb80737c43c6d0bdee476"
    sha256 cellar: :any,                 x86_64_linux:      "d2023e77d214bb26a8903c42728a709b9e9d75e02a6b4946a4254b6e6bbcc725"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/GoogleCloudPlatform/berglas/v2/internal/version.name=berglas
      -X github.com/GoogleCloudPlatform/berglas/v2/internal/version.version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"berglas", "completion", shells: [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/berglas -v")

    out = shell_output("#{bin}/berglas list -l info homebrewtest 2>&1", 61)
    assert_match "could not find default credentials.", out
  end
end
