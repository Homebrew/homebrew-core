class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.81.1.tar.gz"
  sha256 "109fbc52d34153afe63cf2cf04f3785c35de024831643c26cf5b6320f1e9231e"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "cd6f52830a5704ab7cdd635af3b3a04f7c0d694a1f52b72c42cdf184aca110e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9592fba3f10aefcb83f6c8f1e03d1ea20d827f511faf04bb3040468282251eef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d2f58c0768f25d2d8a31b6caf95cea7face39ab0e8486911ee3e4704053cb95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "023164132f134f5a5747a27b84758ba0342a69e228429255250ecbc7febb1d7b"
    sha256 cellar: :any,                 arm64_linux:       "55be17255a4cf3965afd79595322522e4f2fccd57c6bfe0d5c5ac1f3e6b7f961"
    sha256 cellar: :any,                 x86_64_linux:      "6edf30dd43d748d3b2a92118c21eae0945341e981e9901a212e5e2eb77a6d43e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
