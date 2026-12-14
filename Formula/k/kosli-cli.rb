class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.1.tar.gz"
  sha256 "b4dc03d1dfc0b4b5fd9ab43644d109aed4f24592e8d84c603dd13e73bed75b7e"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7622f3483c5df61a2a5f6c537e7e9ea65d0e2b22c4e9dbc2affeacc9d75ee390"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb880f8073b160a45048cdce1610a6035151297686fc0d3a3576d66311d8a695"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8cb0f30b3791454b121cbbeeada065090eac36bf05db411a711e116dc8842a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71483cd9ee0e278e375ca2352f82f18517cb0630479a0ee920ebea6f1b4b9159"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3afe01bbeb7c3c4c30c5b98ab8c33122e8af219283833051ccb91cfc16288cc3"
    sha256 cellar: :any,                 x86_64_linux:      "3272e8e1dac0c862f621f9259bdfcc0580416a214c4e393c3044075e8d44ab3b"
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
