class Cryptography < Formula
  desc "Cryptographic recipes and primitives for Python"
  homepage "https://cryptography.io/en/latest/"
  url "https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz"
  sha256 "1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483"
  license any_of: ["Apache-2.0", "BSD-3-Clause"]
  compatibility_version 2
  head "https://github.com/pyca/cryptography.git", branch: "main"

  bottle do
    manifest_sha256 "22fc5635b642477b866ce7dbda46e64b5fdc63fa24c2a27f1dc6816fcd32c886"
    sha256 cellar: :any, arm64_golden_gate: "dab6682fe32b2e76107606f477756670c992b2e40b35add068a0fd23f42cdf87"
    sha256 cellar: :any, arm64_tahoe:       "5a2593a7ec136f6d932bff15dba7559486441afc65663cc2dc7579acec7a4ec6"
    sha256 cellar: :any, arm64_sequoia:     "49445f9c6fc21f5eea9cb1e3b65b7711e569ec90a8ac342a9b8bdc5c7d21421d"
    sha256 cellar: :any, arm64_linux:       "9770c4419c40f7707c6d2180665f018b2a9a35b570a6410924b7d6cd68e2d599"
    sha256 cellar: :any, x86_64_linux:      "3e0a1cd100881efbae446e9845e6180b9dca7136c7b5eb0214c7b8f5e522eb5c"
  end

  depends_on "maturin" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "rust" => :build
  depends_on "cffi"
  depends_on "openssl@4"

  pypi_packages exclude_packages: ["cffi", "pycparser"]

  deny_network_access!

  def fetch
    # Maturin needs all targets fetched
    system "cargo", "fetch", "--locked"
  end

  def install
    # TODO: Avoid building multiple times as binaries are already built in limited API mode
    python3_interpreters.each do |python3|
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      from cryptography.fernet import Fernet
      key = Fernet.generate_key()
      f = Fernet(key)
      token = f.encrypt(b"homebrew")
      print(f.decrypt(token))
    PYTHON

    python3_interpreters.each do |python3|
      assert_match "b'homebrew'", shell_output("#{python3} test.py")
    end
  end
end
