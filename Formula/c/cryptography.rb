class Cryptography < Formula
  desc "Cryptographic recipes and primitives for Python"
  homepage "https://cryptography.io/en/latest/"
  url "https://files.pythonhosted.org/packages/11/47/8efef61675188cc7d2c2aa1198510e945f09da25be72865373a39fc6e8d6/cryptography-51.0.0.tar.gz"
  sha256 "e0de4d4939458eb3e8efac86b398959959930babc6931572792f9ba8e5c5d47d"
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
