class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.67.0.tar.gz"
  sha256 "863278331bc7472830ffd50db698f8530619aca89161fae87c4931b0b84052df"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e4cc081e7a9c1a2a0523254923a38284f83a9850bc29bc51352c39768359e709"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "154abb6ab8922b7060914196c1f37116285ccb921581c8e73fd05662dc1c61d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "004f2ab60bc751fef54e1cb018a7e5906beec487c1763ce8c3a1ca4d3eb70b9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15157f1f28a01ea71a9eb911dcede18918fca3393de3bbac5ee4fe25d394c400"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bec880f32734768a1e8f8a9d3b8b8849ae41549217c3d6ad699fabe717e064a9"
    sha256 cellar: :any,                 x86_64_linux:      "c3dc37d881571af4f7addb47a58a88672f5e0b476b1c46bbe06eab57c3a2ecad"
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
