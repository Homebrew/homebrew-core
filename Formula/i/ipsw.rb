class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.764.tar.gz"
  sha256 "c18d8aacbdb0cf4b179ed740faf4a286af06847431d4ffa520d45a0cba9f6412"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c5f57bccddc7ab3dcd4587753d5df9a2b7a72448bf986252b04b5a9b6d84186c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1496c0846486d15f7feb567e4e7e356f974f2b7bbd09d6f173cda2b5eca2055"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecb974e352ac9daf314ae9349fbd961ff974265ae6e556513d1de11f4ca983c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28062797fd26ee754d49fd24b0553fe490aa188855486905d5210b082c96fae9"
    sha256 cellar: :any,                 arm64_linux:       "d46e07274b51775899493cc72393fa66b798ae8d5b9ee61f9850ca3aad49022f"
    sha256 cellar: :any,                 x86_64_linux:      "85d48635f75394d1a0a847d20080eda55b8b6782cd2360cf9b35e4208b6b4dc7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppVersion=#{version}
      -X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppBuildCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/ipsw"
    generate_completions_from_executable(bin/"ipsw", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ipsw version")

    assert_match "iPad Pro (12.9-inch) (6th gen)", shell_output("#{bin}/ipsw device-list")
  end
end
