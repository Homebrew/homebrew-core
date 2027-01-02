class BatExtras < Formula
  desc "Bash scripts that integrate bat with various command-line tools"
  homepage "https://github.com/eth-p/bat-extras"
  url "https://github.com/eth-p/bat-extras/archive/refs/tags/v2027.01.02.tar.gz"
  sha256 "7a367389ee3fd708fe8693acb78317ae35187f8838ea425660b52e982a6acf43"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "70e360bcc2c403534196c2adfdd95c9029e6dfb80d980fca4818b877c90e8bde"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d08e66ca247c07904994deaaf22364b48dd0c2e4fd5934538316dc82323bcb4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57db40d0986bec6d48ff763dd06224dae5462a5ef71ceb37ddf4a87042ff1d09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8d8cfccea86778ec69c15c6e9c4d7a39986865133b4f2f5c7a8ce5a710a772f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1c5b1d88aacae09c588f11c7e9d0f9be0dfb03c3039fc50c6f49838285716ce7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1c5b1d88aacae09c588f11c7e9d0f9be0dfb03c3039fc50c6f49838285716ce7"
  end

  depends_on "bat" => [:build, :test]
  depends_on "shfmt" => :build
  depends_on "ripgrep" => :test

  deny_network_access!

  def install
    system "./build.sh", "--prefix=#{prefix}", "--minify", "all", "--install"
  end

  test do
    system bin/"prettybat < /dev/null"
    system bin/"batgrep", "/usr/bin/env", bin
  end
end
