class Appwrite < Formula
  desc "Command-line tool for Appwrite"
  homepage "https://appwrite.io"
  url "https://github.com/appwrite/sdk-for-cli/archive/refs/tags/28.18.1.tar.gz"
  sha256 "efbf118758e757adb27d82cb37494a1d10249ed988f094ab5639f1ae6900f091"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "6cb71d50e4c5250dee72c0a4313782b98e7be082f1db0c76ba50f8f1fd196fdc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "201d1aecc9045a77075c38d8f4bb76440327701a0dee3b3ed1e297d989be6333"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "201d1aecc9045a77075c38d8f4bb76440327701a0dee3b3ed1e297d989be6333"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "201d1aecc9045a77075c38d8f4bb76440327701a0dee3b3ed1e297d989be6333"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2322665e8bbdf4285b9361ca4c1a14f8e8efd1b6096c2f038750eaa11b69cdfa"
    sha256 cellar: :any,                 x86_64_linux:      "fe32b0f1ed0aa6d4ecfa7c5ffb6c87f63dce682c33eb87dba9e5bd956c11bc3e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # `go mod tidy` needs module metadata beyond what `go mod download` fetches
    system "go", "mod", "tidy"
  end

  def install
    # https://github.com/appwrite/sdk-for-cli/blob/4399a3321898f40cf982acbd4859d506c9d4d9f4/.goreleaser.yaml#L19-L22
    system "go", "mod", "tidy"
    system "go", "build", *std_go_args(ldflags: "-X github.com/appwrite/sdk-for-cli/internal/app.Version=#{version}")

    generate_completions_from_executable(bin/"appwrite", "completion")
  end

  test do
    output = shell_output("#{bin}/appwrite client --endpoint http://localhost/v1 2>&1", 1)
    assert_match "Error: invalid endpoint", output

    assert_match version.to_s, shell_output("#{bin}/appwrite --version")
  end
end
