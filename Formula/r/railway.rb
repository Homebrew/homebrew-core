class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.80.3.tar.gz"
  sha256 "80584016bd6a1289835c1015f07f8c012b15d62312ba173dfeb170c4ccfd53e3"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "d62a330b056609acc73417a3e270dcce930f9a6c0d048b5acd008b375cbf0dca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e66d49ebb01fd0c42613fe31192654b98858093ed7039ae1cb0c1c566266517"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eac5196f31707c5c97d9b83bffd25321513f4b4741acbb120a510e58b9c2bd77"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca009477da6ea4767296637d836236d4b1d3d2c24a79f30c6dd658460ae79746"
    sha256 cellar: :any,                 arm64_linux:       "068729257dedcca74971ee1ecd1414f89fa1de39f14a93026fe466e52e08e021"
    sha256 cellar: :any,                 x86_64_linux:      "83d9fbbf93acad2bb1aacef007724fb0cdb24426ffaf2914009e14944bbfa0aa"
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
