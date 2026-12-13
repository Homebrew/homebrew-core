class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.81.1.tar.gz"
  sha256 "109fbc52d34153afe63cf2cf04f3785c35de024831643c26cf5b6320f1e9231e"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "c8ac392d8b242b5d2dac091066edc84a35a7ac8adbd4ab21a77862f20bf9b0ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22e711cf7d4784ac6b59553e5fab01e1031d67372d476bdf6e9e8a1e38fd7a4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a3b8f521b2a1a5e11bc4bd413432660dc9774a6308cef90d21df50ee494e57b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7cdead8608fe9271de4e9c71e96136216bbd41890118880dd46ad3b1efb73a8"
    sha256 cellar: :any,                 arm64_linux:       "038a27f684eed895198162db2b0a635d1f9d68557cf99d6b0c509322665ac2e7"
    sha256 cellar: :any,                 x86_64_linux:      "2604da472bde8bde3138096a7e76d2b32e7f1c77817eb44ab962ee338444d4b6"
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
