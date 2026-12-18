class Pyperf < Formula
  include Language::Python::Virtualenv

  desc "Toolkit to run Python benchmarks"
  homepage "https://pyperf.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/f9/8e/3edccdd1debc4ff534ebb37fd36a2201f3ec58adc333a77b924eddcaec73/pyperf-2.11.0.tar.gz"
  sha256 "e53813a2d97dc5a89760cf660dbd1b6a142558fcb6d32b3529c8a6b2d03dbdf8"
  license "MIT"
  head "https://github.com/psf/pyperf.git", branch: "main"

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
