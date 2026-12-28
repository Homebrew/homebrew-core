class Faker < Formula
  include Language::Python::Virtualenv

  desc "Python-based fake data generator"
  homepage "https://faker.readthedocs.io"
  url "https://github.com/joke2k/faker/archive/refs/tags/v40.83.0.tar.gz"
  sha256 "efb2d7be71fa614af12ec0b791a729810607708c11f549d5c761f61f57691129"
  license "MIT"

  bottle do
    manifest_sha256 "29b6efa5daac0fe808750507879319d414786f46c65eb8a8977356193a6ade5a"
    sha256 cellar: :any_skip_relocation, all: "ec90f85e61e561952cf8f402382499436d73f5f566b7d38523655c846da6d0cb"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "{'ssn': '150-19-7120', 'name': 'Christian Blake'}",
                 shell_output("#{bin}/faker --seed 12345 profile ssn,name")
  end
end
