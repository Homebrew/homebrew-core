class Pygit2 < Formula
  desc "Bindings to the libgit2 shared library"
  homepage "https://www.pygit2.org/"
  url "https://files.pythonhosted.org/packages/bc/98/7bdc6cb5417cd3a0781140d8284d10ac5d81a74733e0df0e1f4db8866eb1/pygit2-1.21.1.tar.gz"
  sha256 "b83b81c05b2aa9552ed0a8d5a5d1c23f6e5526c2cae1478846718bd1fa35433a"
  license "GPL-2.0-only" => { with: "GCC-exception-2.0" }
  revision 1
  compatibility_version 1
  head "https://github.com/libgit2/pygit2.git", branch: "master"

  bottle do
    manifest_sha256 "55d348e7142162366be29e1a7ae2a342c891f39637d157e0a375cae254a2c700"
    sha256 cellar: :any, arm64_golden_gate: "c88590932940ce44d766df3489c1cf4f853c2b58ef4e10e3e744b2a6b510c99f"
    sha256 cellar: :any, arm64_tahoe:       "f4522f4d88a04ca0320c536625c721ae68d441e917b809d459108903dad584a6"
    sha256 cellar: :any, arm64_sequoia:     "abd302b3f7630d916728abd38ba77a40d4be38f5b00cc874a0880a0aa2dd3ea1"
    sha256 cellar: :any, arm64_linux:       "28457f51c74eef598b50a2419e39aabe15b0dce116cfba3b776c3e5eedb4324a"
    sha256 cellar: :any, x86_64_linux:      "bc75782393b84f39adbab748218eb130abf1394b176953e232ef015bda2d4bf7"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "cffi"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/libgit2/pygit2/commit/2ab0f41207de

  pypi_packages exclude_packages: %w[cffi pycparser]

  deny_network_access!

  def install
    python3_interpreters.each do |python3|
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  test do
    assert_empty resources, "This formula should not have any resources!"

    python3_interpreters.each do |python3|
      pyversion = Language::Python.major_minor_version(python3).to_s

      (testpath/pyversion/"hello.txt").write "Hello, pygit2."
      mkdir pyversion do
        system python3, "-c", <<~PYTHON
          import pygit2
          repo = pygit2.init_repository('#{testpath}/#{pyversion}', False) # git init

          index = repo.index
          index.add('hello.txt')
          index.write() # git add

          ref = 'HEAD'
          author = pygit2.Signature('BrewTestBot', 'testbot@brew.sh')
          message = 'Initial commit'
          tree = index.write_tree()
          repo.create_commit(ref, author, author, message, tree, []) # git commit
        PYTHON

        system "git", "status"
        assert_match "hello.txt", shell_output("git ls-tree --name-only HEAD")
      end
    end
  end
end
