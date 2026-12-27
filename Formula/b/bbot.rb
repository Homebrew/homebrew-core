class Bbot < Formula
  include Language::Python::Virtualenv

  desc "OSINT automation tool"
  homepage "https://www.blacklanternsecurity.com/bbot/"
  url "https://files.pythonhosted.org/packages/1c/20/b8e05ed9ecfa3a6a5d4158e9f6f73e810373f714815b0cd637c67e1ed2e4/bbot-3.1.1.tar.gz"
  sha256 "61541b12c0622db28023d77779b5c099139dd1a25006c646931936317faa5b51"
  license "AGPL-3.0-only"
  head "https://github.com/blacklanternsecurity/bbot.git", branch: "stable"

  bottle do
    manifest_sha256 "6b916e62298387b2356131a3c039bafaff48ec388fe416733fe04df50c17ec78"
    sha256 arm64_golden_gate: "6b8721631ec6c4dc4ffce131f0e92b57287c6d86bf946ff10c91290ee7455ba3"
    sha256 arm64_tahoe:       "7487a190b17857f54689333ad563561a9f9d10299a569646c9bf4fa77b410249"
    sha256 arm64_sequoia:     "c1c3c2b74c4100bd75f35066f9a0994eceeb3d54c18ddec9c4ad67f837e11e21"
    sha256 arm64_linux:       "5be9cd1f83ff64081bf8db63638aa62534a7c2a64df051ea6d1629940c03e6e1"
    sha256 x86_64_linux:      "0a7b185518805f2f9e10ba1b8fb21d2d1a5a224a5e2ad0bc5cc50b6cee848025"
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
    url "https://files.pythonhosted.org/packages/70/8f/a366660659cbbb76e9667021694495a74d4078074320cd6d757aeaa79fa2/cachetools-8.0.5.tar.gz"
    sha256 "cc2dbc2ee6c37e275b479eb2d3600582ac084a2018c19d2365be32f039264300"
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
    url "https://files.pythonhosted.org/packages/33/44/5d37914469482422d81588e1fa7b887f4ce7766bff6cae20fa3c954f306e/filelock-4.6.1.tar.gz"
    sha256 "b72b07931ad7e6033dd8c056d539727a97ada691de0b78cdc4c6cdc917fcc5c0"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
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
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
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
    url "https://files.pythonhosted.org/packages/76/a3/89358ba8afd9d20f9cda7043c5ef26bbb69a563a5b068a9df9e51c2dc0de/pycryptodome-4.8.0.tar.gz"
    sha256 "5b3f2e89b0c2850ece98c8df35aac1b7b5fece17a48bf09b2cab04c64662c562"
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
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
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
    url "https://files.pythonhosted.org/packages/d0/26/2cd27250d7c1734919a02a3a4db7212e4ea3615ccf24109d9f5bc4258692/regex-2026.12.10.tar.gz"
    sha256 "85c33bab61df950b78b0084d72bd1ef636da68aaab453bd7a9852d3cbdb98c0f"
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
    url "https://files.pythonhosted.org/packages/6a/1a/6be7f2948e3451db491bda7a8aaa4838d93c41953a3bc450ddba343b2038/soupsieve-4.1.5.tar.gz"
    sha256 "ecf116ecab8a6e45683751760e7b0808a830695ee0323ccb297bb25cb2f40646"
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
    url "https://files.pythonhosted.org/packages/5f/3a/745090a9aa5928b932e875fb706eda9f957f9455d60c114400e9a23fbc02/typer-0.29.4.tar.gz"
    sha256 "e28fb5e6b0c64359149bd670a79d3b3bd201136613ea94c85ef84c6c86e17ce6"
  end

  resource "unidecode" do
    url "https://files.pythonhosted.org/packages/94/7d/a8a765761bbc0c836e397a2e48d498305a865b70a8600fd7a942e85dcf63/Unidecode-1.4.0.tar.gz"
    sha256 "ce35985008338b676573023acc382d62c264f307c8f7963733405add37ea2b23"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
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
