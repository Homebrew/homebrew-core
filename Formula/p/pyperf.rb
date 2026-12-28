class Pyperf < Formula
  include Language::Python::Virtualenv

  desc "Toolkit to run Python benchmarks"
  homepage "https://pyperf.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/f9/8e/3edccdd1debc4ff534ebb37fd36a2201f3ec58adc333a77b924eddcaec73/pyperf-2.11.0.tar.gz"
  sha256 "e53813a2d97dc5a89760cf660dbd1b6a142558fcb6d32b3529c8a6b2d03dbdf8"
  license "MIT"
  head "https://github.com/psf/pyperf.git", branch: "main"

  bottle do
    manifest_sha256 "34c5d9b78a235d6509e14395465ba4937770bf1ceec57e72c1a1c68be46f5bf3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5fdadbd7db3b352bcbc014efff0e4ee639126bd2a3e50f579acac3076674b1ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e153b9c4d3e31006801eed7c4e5b2547acbf12b9c737836c68c6b59a5e810f28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21940e8047ca3909d99e5ccb41230207746cb30afc7e7de3d3cb749182f0c39b"
    sha256 cellar: :any,                 arm64_linux:       "f8734f5326311bd21ba4aaa9d47a4e77bf6d37b06177c7a7001fdd4b64bcdfbd"
    sha256 cellar: :any,                 x86_64_linux:      "135155d3bebd3de1747adedb37810824c7a23c756840ebbefb74a8133364dce6"
  end

  depends_on "python@3.15"

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    system bin/"pyperf", "timeit", "--processes=2", "--values=3", "--warmups=1", "--loops=100",
                         "--output=bench.json", "sum(range(100))"
    assert_match "Total number of values: 6", shell_output("#{bin}/pyperf stats bench.json")
  end
end
