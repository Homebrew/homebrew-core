class Nufmt < Formula
  desc "Formatter for Nushell scripts"
  homepage "https://github.com/nushell/nufmt"
  url "https://github.com/nushell/nufmt/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "b4b67cb3fa9d81bbc4825cff72ddc93687503f13d6a94c4ebe842199cd9d22a8"
  license "MIT"
  head "https://github.com/nushell/nufmt.git", branch: "main"

  bottle do
    manifest_sha256 "5b6ec3443e9a266f42bbabf0894a9c85209cf6ec3c11a80c2da6b5cf84b068fe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9d9c4e6c8f942a5bdf34e6e95a199bae0e2839971144ed07d39a203eb3d45b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73dca7b6137f5d3de8b2ec1821ed88b006f648e9adf5dbaf92cac69f7b3c7a44"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08ce5419e7be9404139579433796f896907cad7373028f740b97f16132591baf"
    sha256 cellar: :any,                 arm64_linux:       "56b3fd2827bd1bd0b5a415d8955d68c5b35bfc7a2052ff329e4efb425f35385c"
    sha256 cellar: :any,                 x86_64_linux:      "1118b007133fba67b729af15e52d1c62a009f553d366c8f6548f1946661085ca"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_equal "let x = 42\n", pipe_output("#{bin}/nufmt --stdin", "let   x   =   42\n", 0)
  end
end
