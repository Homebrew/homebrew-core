class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.64.0.tar.gz"
  sha256 "371b0f04658d18fd92e69e78efa2382e4ba63758c6236a8cdca0cd891162627f"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "42d735d7502e45b5730d00187df94d56018f41cb3225d83e736b18e079335065"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c0e274f646648dbfbbdb860f522660a5a813aba150e159b389d1551f43598bfb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfaa390e13bcff1d0ac584ec62eb6af5b5484d9087c39cfec01b72321e49ec1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3fd3c6192b53844b16ae783fa4c9b10bc8ad1642544e34853c6bd44ec654de87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "da3b7ab6e3354eb729fcd787e4247c7a7051f259a1da2c461f8c3ed9b6f24d60"
    sha256 cellar: :any,                 x86_64_linux:      "900867b007935445acd00ac14195a5264f59a04a03fb5f9c811be61a019408b2"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
