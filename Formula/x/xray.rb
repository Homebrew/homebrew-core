class Xray < Formula
  desc "Platform for building proxies to bypass network restrictions"
  homepage "https://xtls.github.io/"
  url "https://github.com/XTLS/Xray-core/archive/refs/tags/v26.12.22.tar.gz"
  sha256 "afc60fed6a42fe60e9206ebf29a3137a84367ab7df68c9e99dee5acbd8e9152f"
  license all_of: ["MPL-2.0", "CC-BY-SA-4.0"]
  head "https://github.com/XTLS/Xray-core.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7cadbb4085e25a455fef7ce30359ea8b124dab1c1017e9cd55edd5502ef6817c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e4b3bf8b60a312b0026db233bb5483f7a8b02f7802081e9d15e10f306dc3cf81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e4b3bf8b60a312b0026db233bb5483f7a8b02f7802081e9d15e10f306dc3cf81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4b3bf8b60a312b0026db233bb5483f7a8b02f7802081e9d15e10f306dc3cf81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20579adb6c9fdf8d22a9de45eace1e6c1ac8a5f0d19c4f7b78a60654fcfb1d80"
    sha256 cellar: :any,                 x86_64_linux:      "95cfe61865a8d58df68a9daf41ef5c5bff22ddd1403ca06800f6aadc5c0cc4be"
  end

  depends_on "go" => :build

  resource "geoip" do
    url "https://github.com/XTLS/Xray-rules-dat/releases/download/20261222001533/geoip-lite.dat"
    version "20261222001533"
    sha256 "0e5380f9386523be10408024796895cf020c723f5983beb16776ea6db697ed6a"

    livecheck do
      url :url
    end
  end

  resource "geosite" do
    url "https://github.com/XTLS/Xray-rules-dat/releases/download/20261222001533/geosite.dat"
    version "20261222001533"
    sha256 "4abb2103fb786456108124e82271ea99ca6f9dd109937f33e7181da614f295ba"

    livecheck do
      url :url
    end
  end

  resource "example_config" do
    # borrow v2ray example config
    url "https://raw.githubusercontent.com/v2fly/v2ray-core/v5.57.2/release/config/config.json"
    sha256 "53b8028f525e728e1a5ee5a58854081701779e5b6c174a345458a9ffbf8524fe"

    livecheck do
      url "https://github.com/v2fly/v2ray-core.git"
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    execpath = libexec/name
    system "go", "build", *std_go_args(output: execpath, ldflags: "-buildid="), "./main"
    (bin/"xray").write_env_script execpath,
      XRAY_LOCATION_ASSET: "${XRAY_LOCATION_ASSET:-#{pkgshare}}"

    resource("geoip").stage do
      pkgshare.install "geoip-lite.dat" => "geoip.dat"
    end
    resource("geosite").stage do
      pkgshare.install "geosite.dat"
    end
    pkgetc.install resource("example_config")
  end

  def caveats
    <<~EOS
      An example config is installed to #{etc}/xray/config.json
    EOS
  end

  service do
    run [opt_bin/"xray", "run", "--config", "#{etc}/xray/config.json"]
    run_type :immediate
    keep_alive true
  end

  test do
    (testpath/"config.json").write <<~JSON
      {
        "log": {
          "access": "#{testpath}/log"
        },
        "outbounds": [
          {
            "protocol": "freedom",
            "tag": "direct"
          }
        ],
        "routing": {
          "rules": [
            {
              "ip": [
                "geoip:private"
              ],
              "outboundTag": "direct",
              "type": "field"
            },
            {
              "domains": [
                "geosite:private"
              ],
              "outboundTag": "direct",
              "type": "field"
            }
          ]
        }
      }
    JSON
    output = shell_output "#{bin}/xray -c #{testpath}/config.json -test"

    assert_match "Configuration OK", output
    assert_path_exists testpath/"log"
  end
end
