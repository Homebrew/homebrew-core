class Faker < Formula
  include Language::Python::Virtualenv

  desc "Python-based fake data generator"
  homepage "https://faker.readthedocs.io"
  url "https://github.com/joke2k/faker/archive/refs/tags/v40.78.0.tar.gz"
  sha256 "7df8c3c53d4678789294754318d932b2ffd68bc49db955c7532da08c6afcbfdc"
  license "MIT"

  bottle do
    manifest_sha256 "52807a27893d3cb608fe8217c5f9785d099a78470a9f0db9110c68d92afaef35"
    sha256 cellar: :any_skip_relocation, all: "5c946f161b906e3f2b7180256b874718bd8b34b3a1a1dc525e065188359f7077"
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
