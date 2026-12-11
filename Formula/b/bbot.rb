class Bbot < Formula
  include Language::Python::Virtualenv

  desc "OSINT automation tool"
  homepage "https://www.blacklanternsecurity.com/bbot/"
  url "https://files.pythonhosted.org/packages/23/93/4259d1e4a232598f1f13eec615dd6c33890c81a7adba33d91e4e34d76748/bbot-3.1.0.tar.gz"
  sha256 "5e17ccf20239a7b64e3e7fa69c1e1183f54489e5e4d452e37706bc6281dc49e2"
  license "AGPL-3.0-only"
  revision 2
  head "https://github.com/blacklanternsecurity/bbot.git", branch: "stable"

  bottle do
    manifest_sha256 "2c86769e24645ed157bcbf802c991e361b433868929b20e45af9982b3d28ab18"
    sha256 arm64_golden_gate: "30957e41d888aff6fe9fa150b87edae5b84fef4e3b1dab6e09ca2f75a7ee5fc6"
    sha256 arm64_tahoe:       "8fa3fc14f245fb16c9d2cd3f42995cd3792d1a52d4468ba98d28033daae7f118"
    sha256 arm64_sequoia:     "76f5a2311302757b898c669ebc75485e97f58a3e2169f71a4287853561f00c65"
    sha256 arm64_linux:       "7e3abfdc34fb8146157dca7cb6cfe9a452b9e49f66b2ecfae52bdfd8104a4179"
    sha256 x86_64_linux:      "ff1a71eb7f66e59def931fdf3f6516f994a8732d9da53a908ff6fa661aad138e"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "openjdk" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build # for meteorjson
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  depends_on "xxhash"
  depends_on "yara"
  depends_on "zeromq"
  depends_on "zstd"

  uses_from_macos "libxml2", since: :ventura
  uses_from_macos "libxslt"

  # orjson has unpatched critical vulnerabilities, so we use its fork meteorjson instead.
  # https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/
  # TODO: This is only a stopgap measure.
  # Check if upstream has mitigated this in both bbot and blastdns.
  pypi_packages exclude_packages: %w[certifi cryptography orjson pydantic],
                extra_packages:   "meteorjson"

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "ansible-core" do
    url "https://files.pythonhosted.org/packages/a0/ab/738458619153c2bd32a8d1c6da68530c1092151a3016f0879ea34998644a/ansible_core-2.22.1.tar.gz"
    sha256 "6e6d1a811f23e811b3279ffc18d856a885647402f60d342276885ba9d5e70475"
  end

  resource "ansible-runner" do
    url "https://files.pythonhosted.org/packages/68/4f/62222b42b52cc771db51ccc77ffac19cc5f0196ff61de7c93585845a819b/ansible_runner-2.4.3.tar.gz"
    sha256 "5f3025529bb968fdc3b627457dd8d418dbf9d53bc73735d50e69c28544d53031"
  end

  resource "asndb" do
    url "https://files.pythonhosted.org/packages/37/3d/f4952fb025d45cd3fff5afcf1914ac72da0f8e8b981cda4fe42067b9cf80/asndb-1.1.1.tar.gz"
    sha256 "9272dd29d649ce5c5f5fcc6c84382488120d8f7571656801c8d970e7afc2a03a"
  end

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "blastdns" do
    url "https://files.pythonhosted.org/packages/8a/7e/6135d0979029ba963f65f293a26aaa73ae6e31736c3732df50ddf4e990db/blastdns-2.0.4.tar.gz"
    sha256 "5e3bb545b90a0ff010b2e1cd92c7dff02e7ac2a560abc97891325334740ccef0"

    patch do
      file "Patches/bbot/blastdns-no-orjson.patch"
      type :unofficial
      resolves "CVE-2026-111182", "CVE-2026-111186", "CVE-2026-111189",
               "CVE-2026-120505", "CVE-2026-120506"
    end
  end

  resource "blasthttp" do
    url "https://files.pythonhosted.org/packages/90/c2/082a4f3ab60863d8d8b345e8ab28d93b206d9fc3a1482220ae98c928ef92/blasthttp-0.10.1.tar.gz"
    sha256 "480f2d128f59779ea569e8aeddee65c3eb613fb83649682896a27bce74d2bb39"
  end

  resource "cachetools" do
    url "https://files.pythonhosted.org/packages/de/12/a6bf1b67246d4f4b6350a357be9516b48edbd6d566387b1ae86f0a563a20/cachetools-7.3.6.tar.gz"
    sha256 "19ffdb620f3bca019c2d504537644053200307889a2da225ce7bc1ab769ab309"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "cloudcheck" do
    url "https://files.pythonhosted.org/packages/7a/01/0139b2042e3bdd115ae0f771ccbac28df0a50594b60fc4c08df4cde78ea1/cloudcheck-11.2.1.tar.gz"
    sha256 "6068689963b91e02fed97ead54cb42f444760b5e5bb1d9c629d565450bd732a0"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/78/e9/5f5cb2638fb4c01226e0077354612cc4662bc41b89dbb4d7e9f9a2faa7b8/filelock-4.4.1.tar.gz"
    sha256 "d56f9fd017c8ca443c70e44615f6c7f02d7396d302520ea9f8af01ce646fc28b"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "lockfile" do
    url "https://files.pythonhosted.org/packages/17/47/72cb04a58a35ec495f96984dddb48232b551aafb95bde614605b754fe6f7/lockfile-0.12.2.tar.gz"
    sha256 "6aed02de03cba24efabcd600b30540140634fc06cfa603822d508d5361e9f799"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "meteorjson" do
    url "https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz"
    sha256 "0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd"
  end

  resource "mmh3" do
    url "https://files.pythonhosted.org/packages/0c/44/d78a578d2c19dc8a8aa2e5586d6b95534cefd1ab98c2a5ec6afcf8e18364/mmh3-5.3.2.tar.gz"
    sha256 "4a47b083ad7d7ae99a8bf0119ca9d5b8aa8d8b0e43d10e477ab90f7a3b0ea382"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pexpect" do
    url "https://files.pythonhosted.org/packages/42/92/cc564bf6381ff43ce1f4d06852fc19a2f11d180f23dc32d9588bee2f149d/pexpect-4.9.0.tar.gz"
    sha256 "ee7d41123f3c9911050ea2c2dac107568dc43b2d3b0c7557a33212c398ead30f"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "ptyprocess" do
    url "https://files.pythonhosted.org/packages/20/e5/16ff212c1e452235a90aeb09066144d0c5a6a8c0834397e03f5224495c4e/ptyprocess-0.7.0.tar.gz"
    sha256 "5c5d0a3b48ceee0b48485e0c26037c0acd7d29765ca3fbb5cb3831d347423220"
  end

  resource "puremagic" do
    url "https://files.pythonhosted.org/packages/dd/7f/9998706bc516bdd664ccf929a1da6c6e5ee06e48f723ce45aae7cf3ff36e/puremagic-1.30.tar.gz"
    sha256 "f9ff7ac157d54e9cf3bff1addfd97233548e75e685282d84ae11e7ffee1614c9"
  end

  resource "pycryptodome" do
    url "https://files.pythonhosted.org/packages/70/b4/824650b6e99ea44e9f5c10f72e39f50f7d5c146cc0cc6378865d132e9666/pycryptodome-4.7.0.tar.gz"
    sha256 "64bca4827d2cd3aa068645da98195797283b0ff5a1a4171576539bb537ccda55"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "python-daemon" do
    url "https://files.pythonhosted.org/packages/3d/37/4f10e37bdabc058a32989da2daf29e57dc59dbc5395497f3d36d5f5e2694/python_daemon-3.1.2.tar.gz"
    sha256 "f7b04335adc473de877f5117e26d5f1142f4c9f7cd765408f0877757be5afbf4"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "pyzmq" do
    url "https://files.pythonhosted.org/packages/e2/e1/ea46ab0d707219c098065a37d2add5b53d3b124241aa19429bcd0863e5b4/pyzmq-27.3.0.tar.gz"
    sha256 "bbedb3d1d99babc625f1dd9d7438acefd442b36b75073fd6bc1ef7c0a4b96d56"
  end

  resource "radixtarget" do
    url "https://files.pythonhosted.org/packages/f5/09/ae967b3e5e5b99a447bceaa27d7d4e12f3631ddac749a21def13b9a0173c/radixtarget-4.3.1.tar.gz"
    sha256 "960181f9c5702db201864d464ac0b792c66d37b928a2d94b3e54ac367ad2120b"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/39/cf/07491202f8d68f879107319bf5cce7fff868b2fef58536644fc3701ff7e4/regex-2026.12.8.tar.gz"
    sha256 "1fe00ea3db025f9e659ae54effd018fe88f24c4935794ed3a9444be7d7c45459"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-file" do
    url "https://files.pythonhosted.org/packages/3c/f8/5dc70102e4d337063452c82e1f0d95e39abfe67aa222ed8a5ddeb9df8de8/requests_file-3.0.1.tar.gz"
    sha256 "f14243d7796c588f3521bd423c5dea2ee4cc730e54a3cac9574d78aca1272576"
  end

  resource "resolvelib" do
    url "https://files.pythonhosted.org/packages/1d/14/4669927e06631070edb968c78fdb6ce8992e27c9ab2cde4b3993e22ac7af/resolvelib-1.2.1.tar.gz"
    sha256 "7d08a2022f6e16ce405d60b68c390f054efcfd0477d4b9bd019cc941c28fad1c"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "setproctitle" do
    url "https://files.pythonhosted.org/packages/49/b0/6b8a516c5a9e9630bd5293db78314ac012f690305fe93beadea388626efb/setproctitle-1.3.8.tar.gz"
    sha256 "cafe209d064a6efb88cb45a03e97981ff8832802b2b5d009dde0197a3b7b41c8"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "soupsieve" do
    url "https://files.pythonhosted.org/packages/0c/68/ea74670eae744f7da505778c4e555dbd7b59bf4458342f56fded9fac09f0/soupsieve-4.1.4.tar.gz"
    sha256 "9f12cb9fabef3bbde8eea07539412512960fe2320d67834b3c5be71d9aea522f"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/7a/53/afac341569b3fd558bf2b5428e925e2eb8753ad9627c1f9188104c6e0c4a/tabulate-0.8.10.tar.gz"
    sha256 "6c57f3f3dd7ac2782770155f3adb2db0b1a269637e42f27599925e64b114f519"
  end

  resource "tldextract" do
    url "https://files.pythonhosted.org/packages/fd/5d/45ece871390ccc985f821353543165bcf3784fa97d8484fd0ca5f2726612/tldextract-5.4.0.tar.gz"
    sha256 "6c9223212c15c25c0da2bf7313893c14f175cb36b64a0c42da67a468e0c61ee3"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/f4/8f/4583099c74623e04610d9df01ff58a9217935e88fdbd4b14167ebe99c134/typer-0.29.3.tar.gz"
    sha256 "8189a53bb9684dc551e0b61e71904b323214884f2eb14bfe71aa859ae980d10a"
  end

  resource "unidecode" do
    url "https://files.pythonhosted.org/packages/94/7d/a8a765761bbc0c836e397a2e48d498305a865b70a8600fd7a942e85dcf63/Unidecode-1.4.0.tar.gz"
    sha256 "ce35985008338b676573023acc382d62c264f307c8f7963733405add37ea2b23"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/21/f7/bc3a25c5ec26ce62ce487690becc2f3710bbc7b33338f005ad390db0b986/websockets-16.1.1.tar.gz"
    sha256 "db234eda965dcce15df96bb9709f587cd87d4d52aaf0e80e2f34ec04c7670c57"
  end

  resource "wordninja" do
    url "https://files.pythonhosted.org/packages/30/15/abe4af50f4be92b60c25e43c1c64d08453b51e46c32981d80b3aebec0260/wordninja-2.0.0.tar.gz"
    sha256 "1a1cc7ec146ad19d6f71941ee82aef3d31221700f0d8bf844136cf8df79d281a"
  end

  resource "xmltodict" do
    url "https://files.pythonhosted.org/packages/54/61/b6c2324063fb38759ba39902b4e534ed56aae81f19adc5a8c2cfe41dac86/xmltodict-1.1.1.tar.gz"
    sha256 "3a039b00d42d599c1d558cfde30e53b803f3cb4328631b56cd2b154f86998445"
  end

  resource "xxhash" do
    url "https://files.pythonhosted.org/packages/c9/b5/3d11d3830ace56d67ea83136c24385c3b07da5a9bc62b73b0b94ac096da3/xxhash-4.1.0.tar.gz"
    sha256 "c9b288e4c1f5dae54417bc8a05e6f6daf505783d916b4783f4dd2f2e7d5db486"
  end

  resource "yara-python" do
    url "https://files.pythonhosted.org/packages/51/38/347d1fcde4edabd338d5872ca5759ccfb95ff1cf5207dafded981fd08c4f/yara_python-4.5.4.tar.gz"
    sha256 "4c682170f3d5cb3a73aa1bd0dc9ab1c0957437b937b7a83ff6d7ffd366415b9c"
  end

  resource "zstandard" do
    url "https://files.pythonhosted.org/packages/a9/ba/74dc874b4da1f85dd007ab39aa8e3d740638c7f23b771241b91dc55fbff9/zstandard-0.26.0.tar.gz"
    sha256 "f8512a3ab00919f3a0352a02478b342bf33f6e71909a07e68a30a87b16c96471"
  end

  patch do
    file "Patches/bbot/no-orjson.patch"
    type :unofficial
    resolves "CVE-2026-111182", "CVE-2026-111186", "CVE-2026-111189",
             "CVE-2026-120505", "CVE-2026-120506"
  end

  allow_network_access! :build

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    ENV["XXHASH_LINK_SO"] = "1"

    venv = virtualenv_install_with_resources without: %w[yara-python zstandard]

    resource("yara-python").stage do
      inreplace "setup.py", "self.dynamic_linking = None", "self.dynamic_linking = True"
      venv.pip_install Pathname.pwd
    end

    resource("zstandard").stage do
      args = std_pip_args(prefix: false, build_isolation: true)
      args << "--config-settings=--build-option=--system-zstd"
      system venv.root/"bin/python", "-m", "pip", "install", *args, "."
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bbot --version")

    assert_path_exists testpath/".config/bbot/bbot.yml"
    assert_path_exists testpath/".config/bbot/secrets.yml"
  end
end
