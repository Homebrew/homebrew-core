class DepScan < Formula
  include Language::Python::Virtualenv

  desc "Security and risk audit tool for project dependencies and container images"
  homepage "https://github.com/owasp-dep-scan/dep-scan"
  url "https://files.pythonhosted.org/packages/83/3a/f4d665afadc1352a2a0ec5d54b7972a7643357bba69916fa673aac5cd238/owasp_depscan-7.0.0.tar.gz"
  sha256 "95b96c81f8b6ecb3fb574374792e4fc3991bd1119029ef4f502205cae3650558"
  license "MIT"

  bottle do
    manifest_sha256 "dc14f26c3aa58e9b8046dffd2491d21780e06f9a661ca756337b3f50aaf63133"
    sha256 cellar: :any, arm64_golden_gate: "5854a9d17484795acf92a1f083a80a31dc77ddac09671a6cd3c2afb5f0e7ae60"
    sha256 cellar: :any, arm64_tahoe:       "35153951ee4ec91a36da3b31b764861ea794049fc76f12ac54c3a4d0c6c3cb4b"
    sha256 cellar: :any, arm64_sequoia:     "768078c954728f79eab80dc480421c6fa3bf6771afea6fd0fdcf9a194085b0ae"
    sha256 cellar: :any, arm64_linux:       "6afecfe794cf69f8ce72745fb5e6f8ca4a65e5d02adbe83c05b144d822c2630f"
    sha256 cellar: :any, x86_64_linux:      "23364eea01eb3666a54da3be7fea08a271a3a37b9a5b186a460b63c013da5f8f"
  end

  depends_on "rust" => :build
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"
  depends_on "rpds-py" => :no_linkage
  depends_on "sqlite" # APSW needs a newer version of SQLite than what macOS ships with.

  # orjson has unpatched critical vulnerabilities, so we use its fork meteorjson instead.
  # https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/
  # TODO: This is only a stopgap measure.
  # Check if upstream (appthreat-vulnerability-db) has mitigated this.
  # https://github.com/AppThreat/vulnerability-db/issues/336
  pypi_packages package_name:     "owasp-depscan[server]",
                exclude_packages: %w[certifi orjson rpds-py],
                extra_packages:   "meteorjson[orjson]"

  resource "aiofiles" do
    url "https://files.pythonhosted.org/packages/41/c3/534eac40372d8ee36ef40df62ec129bee4fdb5ad9706e58a29be53b2c970/aiofiles-25.1.0.tar.gz"
    sha256 "a8d728f0a29de45dc521f18f07297428d56992a742f0cd2701ba86e44d23d5b2"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "appdirs" do
    url "https://files.pythonhosted.org/packages/d7/d8/05696357e0311f5b5c316d7b95f46c669dd9c15aaeecbb48c7d0aeb88c40/appdirs-1.4.4.tar.gz"
    sha256 "7d5d0167b2b1ba821647616af46a749d1c653740dd0d2415100fe26e27afdf41"
  end

  resource "appthreat-vulnerability-db" do
    url "https://files.pythonhosted.org/packages/39/12/f51e839a4b9b9507493a03bdd2f729ebb8a270986ab6bbb6a5a62e576f9d/appthreat_vulnerability_db-7.0.11.tar.gz"
    sha256 "f194c95f6b7af0f1041fe54cf9234ee963e30d18c41b116d93a5cfb0cfd5cb04"
  end

  resource "apsw" do
    url "https://files.pythonhosted.org/packages/a2/7a/6b749a7dc597ae5ec6a43700ea0dc18f9a37f9a66135996e70404a6de830/apsw-3.55.0.0.tar.gz"
    sha256 "767303c3103d579aac8e4133a3b45ed2bf1eb92333460bf40c265fd8bf56dfb9"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "blinker" do
    url "https://files.pythonhosted.org/packages/21/28/9b3f50ce0e048515135495f198351908d99540d69bfdc8c1d15b73dc55ce/blinker-1.9.0.tar.gz"
    sha256 "b4ce2265a7abece45e7cc896e98dbebe6cead56bcf805a3d23136d145f5445bf"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "custom-json-diff" do
    url "https://files.pythonhosted.org/packages/b6/f9/670514efaceb028f739106231acfae1813638387742e130cd5561949c10e/custom_json_diff-2.1.6.tar.gz"
    sha256 "26d62a7f2fc61327c3bcda00b65d820f503682f242afcb1d2305186f8745e10e"
  end

  resource "cvss" do
    url "https://files.pythonhosted.org/packages/a5/f6/1f7d315de23f39bbc32b94bb6b33a1b6124856037bfaa3f8bdb1a49584fa/cvss-3.6.tar.gz"
    sha256 "f21d18224efcd3c01b44ff1b37dec2e3208d29a6d0ce6c87a599c73c21ee1a99"
  end

  resource "defusedxml" do
    url "https://files.pythonhosted.org/packages/0f/d5/c66da9b79e5bdb124974bfe172b4daf3c984ebd9c2a06e2b8a4dc7331c72/defusedxml-0.7.1.tar.gz"
    sha256 "1bb3032db185915b62d7c6209c5a8792be6a32ab2fedacc84e01b52c51aa3e69"
  end

  resource "ds-analysis-lib" do
    url "https://files.pythonhosted.org/packages/9d/c4/31c0d40c44f1ff5c4951aa3d8d1319cc54179a7ddbd515984e682d7e5337/ds_analysis_lib-7.0.0.tar.gz"
    sha256 "ec49cc21541f60033c7bc002fa70aa7814d724dcce2c84d96cde7a6fc7cdeebb"
  end

  resource "ds-server-lib" do
    url "https://files.pythonhosted.org/packages/1c/22/d4e4eddcda502dd90cfbee30f80073cfd85235ed48036c391ba08fcf5d28/ds_server_lib-7.0.0.tar.gz"
    sha256 "fcd62502c750531b0457531150ade0716d68b481281a26282c8b92dea2172317"
  end

  resource "ds-xbom-lib" do
    url "https://files.pythonhosted.org/packages/af/81/62038b8023dc06fe8bfd33fb532aa39f5e644c149e2b1b9095b9a9b5de34/ds_xbom_lib-7.0.0.tar.gz"
    sha256 "da30b96f6c6c7fb112bfc3d47ec93da3c008ff7188d0f948a19967eef5de9a18"
  end

  resource "flask" do
    url "https://files.pythonhosted.org/packages/26/00/35d85dcce6c57fdc871f3867d465d780f302a175ea360f62533f12b27e2b/flask-3.1.3.tar.gz"
    sha256 "0ef0e52b8a9cd932855379197dd8f94047b359ca0a78695144304cb45f87c9eb"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "h2" do
    url "https://files.pythonhosted.org/packages/e7/85/7c366e69d84c17bb778fe41419e1fbcce3033d5b7ce29bbffff0a98b859f/h2-4.4.1.tar.gz"
    sha256 "4e866ffb1a869ae14dd9b5e6beb5c24a13da0495ad72b65925ded182521c1516"
  end

  resource "hpack" do
    url "https://files.pythonhosted.org/packages/26/5b/fcabf6028144a8723726318b07a32c2f3314acdff6265743cf08a344b18e/hpack-4.2.0.tar.gz"
    sha256 "0895cfa3b5531fc65fe439c05eb65144f123bf7a394fcaa56aa423548d8e45c0"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "hypercorn" do
    url "https://files.pythonhosted.org/packages/44/01/39f41a014b83dd5c795217362f2ca9071cf243e6a75bdcd6cd5b944658cc/hypercorn-0.18.0.tar.gz"
    sha256 "d63267548939c46b0247dc8e5b45a9947590e35e64ee73a23c074aa3cf88e9da"
  end

  resource "hyperframe" do
    url "https://files.pythonhosted.org/packages/e1/6c/ff793f5b8bc5e8548f83a26ef776df7490610cd7a6d0678319b3d6aa4e7b/hyperframe-6.2.1.tar.gz"
    sha256 "658cb6ca4f0e58c48650f696e47f77cb4245c717f0ecb26b07eb6adabdc6f12f"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "itsdangerous" do
    url "https://files.pythonhosted.org/packages/9c/cb/8ac0172223afbccb63986cc25049b154ecfb5e85932587206f42317be31d/itsdangerous-2.2.0.tar.gz"
    sha256 "e0050c0b7da1eea53ffaf149c0cfbb5c6e2e2b69c4bef22c81fa6eb73e5f6173"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "json-flatten" do
    url "https://files.pythonhosted.org/packages/a1/06/e6a7046e71488a899a990206dc2426e8b9192ab7a341bb95a75ac1c88922/json_flatten-0.3.1.tar.gz"
    sha256 "70e813acf431b1ab7e9eb7b98f5733d307d6b9d27b553a344904b9c8eafdad3a"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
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

  resource "meteorjson-orjson" do
    url "https://files.pythonhosted.org/packages/52/89/a95b8da0b21bb1987bd553984fa083ed4eeae6e4e3e67e715b6c348eea77/meteorjson_orjson-0.1.0.tar.gz"
    sha256 "b43973a9496bf1c36de33bd3a065e1031f2fc6e3c6779024d774e8c3ba02a652"
  end

  resource "packageurl-python" do
    url "https://files.pythonhosted.org/packages/f5/d6/3b5a4e3cfaef7a53869a26ceb034d1ff5e5c27c814ce77260a96d50ab7bb/packageurl_python-0.17.6.tar.gz"
    sha256 "1252ce3a102372ca6f86eb968e16f9014c4ba511c5c37d95a7f023e2ca6e5c25"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "priority" do
    url "https://files.pythonhosted.org/packages/f5/3c/eb7c35f4dcede96fca1842dac5f4f5d15511aa4b52f3a961219e68ae9204/priority-2.0.0.tar.gz"
    sha256 "c965d54f1b8d0d0b19479db3924c7c36cf672dbf2aec92d43fbdaf4492ba18c0"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "quart" do
    url "https://files.pythonhosted.org/packages/6b/81/34396f67e09e7a0609261f1ef0f43b26f5d67e8f2dc4d34b4953061560f2/quart-0.23.1.tar.gz"
    sha256 "1ca848415910bd2eb75e9d9b452388f892a37be222602a373622e6c633d1efbf"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "semver" do
    url "https://files.pythonhosted.org/packages/bd/06/bef2db55012e56fc92c0fa9dd29feb5f2af4936a0e171c54d30949ff47ce/semver-3.2.2.tar.gz"
    sha256 "ac792a1e542488942e6f13c86a5357c32aa2563a7c5f40b05fd5ff6ef6049dc1"
  end

  resource "toml" do
    url "https://files.pythonhosted.org/packages/be/ba/1f744cdc819428fc6b5084ec34d9b30660f6f9daaf70eead706e3203ec3c/toml-0.10.2.tar.gz"
    sha256 "b3bda1d108d5dd99f4a20d24d9c348e91c4db7ab1b749200bded2f839ccbe68f"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "werkzeug" do
    url "https://files.pythonhosted.org/packages/a4/34/4dd12fc8bb7d61c91467ec3efe415ffa7d5456f799954b40c5bbaeae470e/werkzeug-3.1.9.tar.gz"
    sha256 "55ca7c70a75689be937aa27f8ff4b018f06ff4838fc73045560bf0f5a1291060"
  end

  resource "wsproto" do
    url "https://files.pythonhosted.org/packages/c7/79/12135bdf8b9c9367b8701c2c19a14c913c120b882d50b014ca0d38083c2c/wsproto-1.3.2.tar.gz"
    sha256 "b86885dcf294e15204919950f666e06ffc6c7c114ca900b060d6e16293528294"
  end

  resource "homebrew-demo-bom", :test do
    url "https://raw.githubusercontent.com/owasp-dep-scan/dep-scan/e83b019078932489fc7d9b90991c6b046ba705bb/packages/analysis-lib/tests/data/vex/demo_bom.json"
    sha256 "078be839bc1458dfcbe8557d08898e514ce119d9e3409eb6e0c0b22caeb28069"
  end

  allow_network_access! :build

  def install
    venv = virtualenv_install_with_resources without: "apsw"
    resource("apsw").stage do
      # Use the brewed SQLite library instead of downloading and building one.
      # https://github.com/rogerbinns/apsw/blob/master/doc/install.rst#advice-for-packagers
      rm "setup.apsw"
      (buildpath/"setup.apsw").write <<~INI
        [build_ext]
        use_system_sqlite_config = True
      INI
      venv.pip_install Pathname.pwd
    end
  end

  service do
    run [opt_bin/"depscan", "serve"]
    environment_variables PATH: std_service_path_env
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/depscan version")

    ENV["VDB_HOME"] = testpath/"vdb"
    resource("homebrew-demo-bom").stage testpath
    args = %w[scan demo_bom.json --offline --no-banner --reports-dir=reports]
    assert_match "Cannot scan without a vulnerability database",
                 shell_output("#{bin}/depscan #{args.join(" ")} 2>&1", 1)

    # The published vulnerability database is large, so store one advisory for the
    # `left-pad@1.3.0` listed in the demo BOM. The BOM does not mention this CVE ID.
    # CVE records identify the assigning organisation by a v4 UUID.
    org_id = "00000000-0000-4000-8000-000000000000"
    (testpath/"advisory.json").write({
      dataType:    "CVE_RECORD",
      dataVersion: "5.2",
      cveMetadata: { cveId: "CVE-2024-99999", assignerOrgId: org_id, state: "PUBLISHED" },
      containers:  {
        cna: {
          providerMetadata: { orgId: org_id },
          descriptions:     [{ lang: "en", value: "Homebrew test advisory" }],
          affected:         [{
            vendor:      "npm",
            product:     "left-pad",
            packageName: "left-pad",
            packageURL:  "pkg:npm/left-pad",
            versions:    [{ version: "1.3.0", status: "affected", versionType: "semver" }],
          }],
        },
      },
    }.to_json)
    (testpath/"store.py").write <<~PYTHON
      import json
      from vdb.lib.cve import CVESource

      with open("advisory.json") as advisory:
          CVESource().store5([json.load(advisory)])
    PYTHON
    system libexec/"bin/python", "store.py"

    system bin/"depscan", *args
    assert_match "CVE-2024-99999", (testpath/"reports/depscan.txt").read
  end
end
