class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.63.1.tar.gz"
  sha256 "859b1f25f2f0dab8725700f75978acce6d26f4736663d0885a21a467f3595501"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "60ead48665e2b441b9dd5f56a9f81a6d20123cfd16231d3b5c1e0a90c4ad9446"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7669ff1d0def5536f629fb38d1fc9897a79064ea5d3158f6917fbe9fdb83c54"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6e5c4a8697908515a770be45ee9d56ea6f312acb79a5ccd3a2d75d2044b86e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77fe343eee20c20548c1cfffcb90b623a028ac9177a33d8459db0c3617392e47"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e847d5eb6fc762b5158f65ba9e02b8c47d2633de1be6d35824613f5c17905e7"
    sha256 cellar: :any,                 x86_64_linux:      "f50ca9ebea66767fa9a8247120e8b1350c4138b0ae94bd896b1e12980238e656"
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
