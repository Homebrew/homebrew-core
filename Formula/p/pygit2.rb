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
    manifest_sha256 "91b206181e596e58a1d0e4e656db2090b62bdeb0b85134d0b66c26a51cab7bd6"
    sha256 cellar: :any, arm64_golden_gate: "fb44dde5203955f300c7b8d8d2ba8d2a8150015f67a17be4d0c9ed51eb546718"
    sha256 cellar: :any, arm64_tahoe:       "6813fe41cf55a1c0e109ef7284cff809f62cecef83ebf6bccf5eba2693f7cffb"
    sha256 cellar: :any, arm64_sequoia:     "eaaf8b7e4bc0772cd470c2aed73fbed16982b47fd65c0cd77179d7d46389dc31"
    sha256 cellar: :any, arm64_linux:       "fb66b8358744a9187f6dc2da59828bc03b6d1a378ec6c2f15b1d4df93841ccfc"
    sha256 cellar: :any, x86_64_linux:      "fd62aabd50a0cf086a1922d3ed0d97f02bf7cedbc3da4e4aad1d07105b3da800"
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
