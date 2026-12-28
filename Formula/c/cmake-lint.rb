class CmakeLint < Formula
  include Language::Python::Virtualenv

  desc "Static code checker for CMake files"
  homepage "https://github.com/cmake-lint/cmake-lint"
  url "https://files.pythonhosted.org/packages/9f/46/9b6c39837be138179347611ec8cb79bf00ff3b54966ee8b63e031a05cf76/cmakelint-1.4.3.tar.gz"
  sha256 "98a1e485318b41eeaf4dee3469ca3039d4745985353ecea208d6dd2c1204c71d"
  license "Apache-2.0"

  bottle do
    rebuild 2
    manifest_sha256 "9e46420d47f03c2414c5acec8a28143e93d4fc78b6a94844614815c69658b8bc"
    sha256 cellar: :any_skip_relocation, all: "ed77dd4088e262aed589c7e9cf52306935289dfe836d9d1e6f434ab3cdacb3e5"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install_and_link(buildpath, build_isolation: false)
  end

  test do
    (testpath/"test.cmake").write <<~CMAKE
      cmake_minimum_required(VERSION 3.10)
      project(TestProject)
    CMAKE

    output = shell_output("#{bin}/cmakelint test.cmake 2>&1")
    assert_match "Total Errors: 0", output

    assert_match version.to_s, shell_output("#{bin}/cmakelint --version 2>&1")
  end
end
