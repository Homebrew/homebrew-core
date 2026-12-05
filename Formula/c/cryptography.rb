class Cryptography < Formula
  desc "Cryptographic recipes and primitives for Python"
  homepage "https://cryptography.io/en/latest/"
  url "https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz"
  sha256 "1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483"
  license any_of: ["Apache-2.0", "BSD-3-Clause"]
  compatibility_version 2
  head "https://github.com/pyca/cryptography.git", branch: "main"

  bottle do
    manifest_sha256 "961e46ed859727966fb04354c52716266c34ac38a84c76d24c72d2993061a5ec"
    sha256 cellar: :any, arm64_golden_gate: "febd08d47b5538973cd969f60e0a032beeb1d8ee8832d2096e568bf8df65b3a1"
    sha256 cellar: :any, arm64_tahoe:       "5cf537c89a2d6e1dd4e88de89431faa57b812558fb03fcb476af04e6edf9c4f5"
    sha256 cellar: :any, arm64_sequoia:     "793bfe5f115e3e690d1f582e3d2934feb470ed330883ba2a2b6009bad9f848a9"
    sha256 cellar: :any, arm64_linux:       "4d438e5956a1f243ce61e47902fac6a89ea60447e6fd8f986eb88b74d2ff7b48"
    sha256 cellar: :any, x86_64_linux:      "14f245692e8e3ecde75a5618adfdde98ae7d4e3732654c5289f592ab51764f73"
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
