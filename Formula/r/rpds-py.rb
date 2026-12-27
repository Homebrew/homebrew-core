class RpdsPy < Formula
  desc "Python bindings to Rust's persistent data structures"
  homepage "https://rpds.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/df/04/a77c9b884034402146cfca306ee4d350f2d42551f21a4b8a31a51755f740/rpds_py-2026.12.2.tar.gz"
  sha256 "25ef24f80492d603a231817ccbbb31c89807cc871b4cc092f326eb16d2682f81"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "d4ec92f930884be75559eaf12d47a9c98735b760a082943976badb23704cab21"
    sha256 cellar: :any, arm64_golden_gate: "a6d661d6dc8cf2d800e1183531ce085234f3cbaaec327eece5c2fa32d466cca6"
    sha256 cellar: :any, arm64_tahoe:       "084f18026139dd312f0db446a04c92929cbc62f5c0670721266b63a419edfedf"
    sha256 cellar: :any, arm64_sequoia:     "a0682ee095b031dd23fc58e830e900aad4dd70e058ed7c8f3db548779bc11acf"
    sha256 cellar: :any, arm64_linux:       "995d585bcdded4787c28a0a4ec8a6784544ab3db8eea8c7aa240903f5e1f2b03"
    sha256 cellar: :any, x86_64_linux:      "b9d408595526b1259844e2352f2bf07760f464898a5d4363ca4333a308c6a4d4"
  end

  depends_on "maturin" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Maturin needs all targets fetched
    system "cargo", "fetch", "--locked"
  end

  def install
    python3_interpreters.each do |python3|
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      from rpds import HashTrieMap, HashTrieSet, List

      m = HashTrieMap({"foo": "bar", "baz": "quux"})
      assert m.insert("spam", 37) == HashTrieMap({"foo": "bar", "baz": "quux", "spam": 37})
      assert m.remove("foo") == HashTrieMap({"baz": "quux"})

      s = HashTrieSet({"foo", "bar", "baz", "quux"})
      assert s.insert("spam") == HashTrieSet({"foo", "bar", "baz", "quux", "spam"})
      assert s.remove("foo") == HashTrieSet({"bar", "baz", "quux"})

      L = List([1, 3, 5])
      assert L.push_front(-1) == List([-1, 1, 3, 5])
      assert L.rest == List([3, 5])
    PYTHON

    python3_interpreters.each do |python3|
      system python3, "test.py"
    end
  end
end
