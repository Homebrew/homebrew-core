class Bittensor < Formula
  include Language::Python::Virtualenv

  desc "SDK and command-line tool for the Bittensor network"
  homepage "https://subtensor.vercel.app/"
  url "https://files.pythonhosted.org/packages/79/47/a52cde1942b520ff00b6bf0c1fb8d87fb2e6320799275efd93bd2bbaf361/bittensor-11.3.15.tar.gz"
  sha256 "91a6bc98c20638ea595581d8f319f2910e6700741ab9b23b2d9c8be11e5d018a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "aa24e930a262736a6a5ea9067b2256b69a08666f27563df13ed0f94ac655023d"
    sha256 cellar: :any, arm64_golden_gate: "f6c9ea21be8f40fccd76ea22ea302e8866ff2bdffb4f52d8386808104a594064"
    sha256 cellar: :any, arm64_tahoe:       "3473417718b8d03bb39bd91fa9307415c7a2090191572493213093430777ff5f"
    sha256 cellar: :any, arm64_sequoia:     "4918b4dd5877f126b3051db094be282619827ced0ffb1647e3faaeb5a4af188b"
    sha256 cellar: :any, arm64_linux:       "e1f7ba858a8a2c44edf9538328f912f2d3809972cb547548c7d78e5147e2e442"
    sha256 cellar: :any, x86_64_linux:      "ce358e16b5f06fb5859da64c05f645b19d3d7b69d36d06acc137563e1ded6dc4"
  end

  depends_on "rust" => :build # for bittensor-core
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  conflicts_with "btcli", "btpd", because: "both install `btcli` binaries"

  pypi_packages exclude_packages: "pydantic"

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "bitarray" do
    url "https://files.pythonhosted.org/packages/59/ce/15d484298062a4e190d09099e261c56a09ad7fcbba4835c240ac29e4f523/bitarray-3.13.0.tar.gz"
    sha256 "b022a531f1010e01f9d7336760243429684f05e2499d5c4c2ce29edb08f30e53"
  end

  resource "bittensor-core" do
    url "https://files.pythonhosted.org/packages/ec/d4/2d47d843108d0b2ac12c266d39d56d4a90fe3b1b2914f61280a3f1af7890/bittensor_core-0.1.22.tar.gz"
    sha256 "bcbcd3cb4d49e602e9f74cb84f1cfef6b6fdcd75a64a9768c2d8d47039d5c2d4"
  end

  resource "ckzg" do
    url "https://files.pythonhosted.org/packages/2b/88/552337d9fc69dc85fb6102c18b73a9f3f77efb39bb9a0c1a8c61bbdd7274/ckzg-2.1.8.tar.gz"
    sha256 "d7bef6b425dca6995457fc59fc5b30211d9b28cbbeee0e7a7bef1372e13f29ca"
  end

  resource "cytoolz" do
    url "https://files.pythonhosted.org/packages/43/ce/d8bd9b5f85b11c7231f7cec791e1248949c8073e9cded5076759d973d35b/cytoolz-1.2.0.tar.gz"
    sha256 "fdd8ded8a93e1be009577fccddaacf78aa21cbe7dc6ec53c229def0198a1ffa5"
  end

  resource "eth-abi" do
    url "https://files.pythonhosted.org/packages/b6/90/8bbcb07308436211a1e9a09a2fbaa259d2a169d3b081ca22525e22d16444/eth_abi-6.0.0.tar.gz"
    sha256 "e83a0ed91f2dadeeb50236d673736fe2edc6fcc0a1c1e13d461192d4b23d5bcc"
  end

  resource "eth-account" do
    url "https://files.pythonhosted.org/packages/74/cf/20f76a29be97339c969fd765f1237154286a565a1d61be98e76bb7af946a/eth_account-0.13.7.tar.gz"
    sha256 "5853ecbcbb22e65411176f121f5f24b8afeeaf13492359d254b16d8b18c77a46"
  end

  resource "eth-hash" do
    url "https://files.pythonhosted.org/packages/3c/f5/c67fc24f2f676aa9b7ab29679d44f113f314c817207cd4319353356f62da/eth_hash-0.8.0.tar.gz"
    sha256 "b009752b620da2e9c7668014849d1f5fadbe4f138603f1871cc5d4ca706896b1"
  end

  resource "eth-keyfile" do
    url "https://files.pythonhosted.org/packages/35/66/dd823b1537befefbbff602e2ada88f1477c5b40ec3731e3d9bc676c5f716/eth_keyfile-0.8.1.tar.gz"
    sha256 "9708bc31f386b52cca0969238ff35b1ac72bd7a7186f2a84b86110d3c973bec1"
  end

  resource "eth-keys" do
    url "https://files.pythonhosted.org/packages/39/58/f54660cffe3f39aad2d80d13b072973ee9134b6cdfd8b4d086419eda997b/eth_keys-0.8.0.tar.gz"
    sha256 "11549b251876fccd7caedd6905e494ea2309aec352ec2579b00ef9978017a964"
  end

  resource "eth-rlp" do
    url "https://files.pythonhosted.org/packages/5f/e1/9719acaa45e6f158ebfc260a97edc71591264c1d09701cf8a30a687a36b0/eth_rlp-3.0.0.tar.gz"
    sha256 "9663e54a4a1c1c847d2d328c1d07e4174ec1c082953fbb42b60e61c501c4931c"
  end

  resource "eth-typing" do
    url "https://files.pythonhosted.org/packages/37/e7/06c5af99ad40494f6d10126a9030ff4eb14c5b773f2a4076017efb0a163a/eth_typing-6.0.0.tar.gz"
    sha256 "315dd460dc0b71c15a6cd51e3c0b70d237eec8771beb844144f3a1fb4adb2392"
  end

  resource "eth-utils" do
    url "https://files.pythonhosted.org/packages/e9/1b/0b8548da7b31eba87ed58bca1d0de5dcb13a6c113e02c09019ec5a6716ed/eth_utils-6.0.0.tar.gz"
    sha256 "eb54b2f82dd300d3142c49a89da195e823f5e5284d43203593f87c67bad92a96"
  end

  resource "hexbytes" do
    url "https://files.pythonhosted.org/packages/27/4f/eabe45c58f2d27cd0b338ecc41b0b475a3751ed70eb1a21db08497e3ceec/hexbytes-2.0.0.tar.gz"
    sha256 "01312fcd5c57e8a8d2d7dd3274dcf84ea50422aff2abcc2d9fd89ad6a32498e5"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "parsimonious" do
    url "https://files.pythonhosted.org/packages/7b/91/abdc50c4ef06fdf8d047f60ee777ca9b2a7885e1a9cea81343fbecda52d7/parsimonious-0.10.0.tar.gz"
    sha256 "8281600da180ec8ae35427a4ab4f7b82bfec1e3d1e52f80cb60ea82b9512501c"
  end

  resource "pycryptodome" do
    url "https://files.pythonhosted.org/packages/a9/75/b8a9ba9a15b1b190d1fb21e75e921934c9bcd7e63e137f96b56ed274328c/pycryptodome-3.24.1.tar.gz"
    sha256 "3f9e74444c0ecbec7af232a95d282c74b114d53212ce075ed17b7fd7dca32bb3"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "qrcode" do
    url "https://files.pythonhosted.org/packages/36/c6/bc72f854906221b32dabed4c1b4b8647870356aeb62b54e3d00758abbd72/qrcode-8.3.1.tar.gz"
    sha256 "1cfeaea9b4412af65ed8a9975473e892d00e6e2fee81fa1ba2d4c6e75a103760"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/d9/ba/c90ca0c8ab62bd547a9d200c2402c19147c2247f5deb4e21701474398be0/regex-2026.12.19.tar.gz"
    sha256 "a37cc60c211acc3964e62acea22188636f90c6d4a017e0b1adf171219f7ae724"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rlp" do
    url "https://files.pythonhosted.org/packages/1e/45/68859ee36a69ddd8fa819d52fab75214de56f05500907e8bf09b5fd7bd75/rlp-5.0.0.tar.gz"
    sha256 "ae8ac791160c160e270f9c7df76e68f4d42bb86a13726d807b9357c312d0bac4"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "toolz" do
    url "https://files.pythonhosted.org/packages/31/6f/ae20c212a07aa2d156c787383d8088a5e045ee39628661edb190c97e1659/toolz-1.2.0.tar.gz"
    sha256 "9667a038e9d6ecba37995e26cb2f59ec6420b6ad8dd9677de59db9b956b08490"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/a8/84/3551659d0d3d54c329b8ac35754c17e4e1270f59910c2c1e5a13f7366d29/typer-0.29.5.tar.gz"
    sha256 "10a9806f2b03a5579ab2ebce39c5daba9c268b61b1a3e485db040ea0e1342e68"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/21/f7/bc3a25c5ec26ce62ce487690becc2f3710bbc7b33338f005ad390db0b986/websockets-16.1.1.tar.gz"
    sha256 "db234eda965dcce15df96bb9709f587cd87d4d52aaf0e80e2f34ec04c7670c57"
  end

  allow_network_access! [:build, :test]

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    ENV["OPENSSL_NO_VENDOR"] = "1"

    # Allow Python 3.15
    inreplace "pyproject.toml", 'requires-python = ">=3.10,<3.15"', 'requires-python = ">=3.10,<3.16"'

    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources.reject { |r| r.name == "bittensor-core" }
    resource("bittensor-core").stage do
      # The sdist keeps `[patch]` entries pointing at vendored crates it does not ship, which breaks `cargo metadata`
      inreplace "Cargo.toml", %r{^(?:evm-gasometer|sc-informant|hickory-proto-\d+) = \{ path = "vendor/.*\n}, ""
      venv.pip_install Pathname.pwd
    end
    venv.pip_install_and_link buildpath

    bin.install_symlink libexec/"bin/btcli"
    bash_completion.install libexec/"share/bash-completion/completions/btcli"
    zsh_completion.install libexec/"share/zsh/site-functions/_btcli"
    fish_completion.install libexec/"share/fish/vendor_completions.d/btcli.fish"
  end

  test do
    wallet_path = testpath/"btcli-brew-test"
    test_wallet_name = "brew-test"
    # Substrate dev seed for //Alice, so the regenerated address is deterministic
    seed = "0xc4fd09cd875228709b3dfca51e1dfc720fdff2c077bacb5aa06ae210eccfa123"
    ss58_address = "5DCrxt3ao2zgdBs3hgAhVZrqJq4KPJo1N9BBTaeJ32T7AaHX"

    global_args = %W[
      --wallet #{test_wallet_name}
      --wallet-path #{wallet_path}
      --json
    ]
    regen_args = %W[
      --seed #{seed}
      --no-password
      --overwrite
    ]
    output = shell_output("#{bin}/btcli #{global_args.join(" ")} wallet regen-coldkey #{regen_args.join(" ")}")

    expected_regen = {
      "coldkey"        => test_wallet_name,
      "crypto_type"    => "sr25519",
      "account_type"   => "standard",
      "signing_scheme" => "sr25519",
      "ss58"           => ss58_address,
      "path"           => wallet_path.to_s,
    }
    assert_equal expected_regen, JSON.parse(output)

    # Check balance of the regenerated wallet on the finney network
    balance_output = shell_output("#{bin}/btcli --network finney #{global_args.join(" ")} wallet balance")
    parsed_balance = JSON.parse(balance_output)
    assert_equal ss58_address, parsed_balance["coldkey"]
    assert_equal 0.0, parsed_balance["free_tao"]
    assert_equal 0.0, parsed_balance["total_value_tao"]
  end
end
