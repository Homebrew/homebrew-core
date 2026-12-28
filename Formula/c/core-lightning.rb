class CoreLightning < Formula
  include Language::Python::Virtualenv

  desc "Lightning Network implementation focusing on spec compliance and performance"
  homepage "https://github.com/ElementsProject/lightning"
  url "https://github.com/ElementsProject/lightning/releases/download/v26.12.1/clightning-v26.12.1.zip"
  sha256 "3e6e5b140a00dcdfe8f9665501d5bb1104d1e3b8d702837b5ee899ee4f786830"
  license "MIT"
  head "https://github.com/ElementsProject/lightning.git", branch: "master"

  # Upstream releases may have an embargo period between when the release is
  # published and the source zip is provided, so we have to check multiple
  # releases to identify the newest one providing a source archive.
  livecheck do
    url :stable
    regex(%r{/v?(\d+(?:\.\d+)+)/clightning[._-]v?\d+(?:\.\d+)+\.zip}i)
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        release["assets"]&.map do |asset|
          match = asset["browser_download_url"]&.match(regex)
          next if match.blank?

          match[1]
        end
      end.flatten
    end
  end

  bottle do
    manifest_sha256 "67c2efb82e78dd012a3f8bfa9d1836472f28837890dbe0f91715fcb053b6b194"
    sha256 arm64_golden_gate: "31148ec07b8610f7cb818c03faed1639e54f76755bf7b98509d7d31abde12b5b"
    sha256 arm64_tahoe:       "7bb64acb253237c533433dc52502ede918321c29a07a5bfa25ae656d4e0dfae4"
    sha256 arm64_sequoia:     "c0ae420c97b553ab69110880441f5584944e69f8bf2193a081df4268d0e324b4"
    sha256 arm64_linux:       "a12aed8aad5250abce055e060524d1e9f745b8e7807dc4a842cf96c0043df426"
    sha256 x86_64_linux:      "83c18243274953dfc31f43842e5fbd2303e4b3c6d63f229a322458a130a3429e"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "libtool" => :build
  depends_on "lowdown" => :build
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "python@3.15" => :build
  depends_on "rust" => :build
  depends_on "uv" => :build
  depends_on "bitcoin"
  depends_on "libsodium"
  depends_on "sqlite"

  uses_from_macos "jq" => :build, since: :sequoia
  uses_from_macos "python"

  on_macos do
    depends_on "gnu-sed" => :build
    depends_on "make" => :build # grouped targets (`&:`) need GNU Make 4.3+
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  pypi_packages package_name:   "",
                extra_packages: ["mako", "setuptools"]

  resource "mako" do
    url "https://files.pythonhosted.org/packages/5a/09/e07c4b5579a79f4b16f8d4f29f6c54514ac787c4ad506b8c4f28a0e6b0bf/mako-1.4.3.tar.gz"
    sha256 "cd6537fe88d5fec315c55c2f8529bc4ce7a9a352ad7db3eeaa6a66e2dd4ec37a"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  allow_network_access! [:build, :test]

  def install
    venv = virtualenv_create(buildpath/"venv", python3)
    venv.pip_install resources
    ENV.prepend_path "PATH", venv.root/"bin"
    ENV["PYTHON"] = python3
    if OS.mac?
      ENV.prepend_path "PATH", formula_opt_libexec("gnu-sed")/"gnubin"
      ENV.prepend_path "PATH", formula_opt_libexec("make")/"gnubin"
    end

    # Avoid `uv run` syncing the workspace, whose test deps lack wheels for our Python
    system "./configure", "--prefix=#{prefix}", "PYTEST="
    system "make", "install"

    rm_r Dir["#{bin}/*.dSYM"]
  end

  test do
    lightningd_output = shell_output("#{bin}/lightningd --daemon --network regtest --log-file lightningd.log 2>&1", 1)
    assert_match "Could not connect to bitcoind using bitcoin-cli. Is bitcoind running?", lightningd_output

    lightningcli_output = shell_output("#{bin}/lightning-cli --network regtest getinfo 2>&1", 2)
    assert_match "lightning-cli: Connecting to 'lightning-rpc': No such file or directory", lightningcli_output
  end
end
