class Faker < Formula
  include Language::Python::Virtualenv

  desc "Python-based fake data generator"
  homepage "https://faker.readthedocs.io"
  url "https://github.com/joke2k/faker/archive/refs/tags/v40.78.0.tar.gz"
  sha256 "7df8c3c53d4678789294754318d932b2ffd68bc49db955c7532da08c6afcbfdc"
  license "MIT"

  bottle do
    manifest_sha256 "4171fe97a551dbebbed753c88bfd9fd816a4eb3d483d93398e80b5ee8706c7c7"
    sha256 cellar: :any_skip_relocation, all: "6436687dcf690181ffe3432570b189875c1c2b8b58416a9a3018e7e26c207c6d"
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
