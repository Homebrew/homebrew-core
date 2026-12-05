class Xurls < Formula
  desc "Extract urls from text"
  homepage "https://github.com/mvdan/xurls"
  url "https://github.com/mvdan/xurls/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "d28561f09f78ff632e04ef606263098ff6bc445e1e7824b77a94501baf999ffc"
  license "BSD-3-Clause"
  head "https://github.com/mvdan/xurls.git", branch: "master"

  bottle do
    manifest_sha256 "8570fdbdfbe17acd978611bff89ecf318971c6845db6db8bd8b43b577a2ca997"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "490edf97eb092ec687c3d254a8fe84a497e34d972ca5a8ec672d5a879a8d4fe0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "490edf97eb092ec687c3d254a8fe84a497e34d972ca5a8ec672d5a879a8d4fe0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "490edf97eb092ec687c3d254a8fe84a497e34d972ca5a8ec672d5a879a8d4fe0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4df3ba317fd8c308ab96cfa314ee1d0eeabf918fdc64fe17fe179ed47bf69b46"
    sha256 cellar: :any,                 x86_64_linux:      "51a71032d0645d2f85ae80e20e6d0e5952e579fd7569a821d6abb38121662ea1"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/xurls"
  end

  test do
    output = pipe_output(bin/"xurls", "Brew test with https://brew.sh.")
    assert_equal "https://brew.sh", output.chomp

    output = pipe_output("#{bin}/xurls --fix", "Brew test with http://brew.sh.")
    assert_equal "Brew test with https://brew.sh/.", output.chomp
  end
end
