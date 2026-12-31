class Xray < Formula
  desc "Platform for building proxies to bypass network restrictions"
  homepage "https://xtls.github.io/"
  url "https://github.com/XTLS/Xray-core/archive/refs/tags/v26.12.31.tar.gz"
  sha256 "f6f3d5d896a5f7bd393b7ef6883232d16b44cc3a52fbc4432809c5952119d3a9"
  license all_of: ["MPL-2.0", "CC-BY-SA-4.0"]
  head "https://github.com/XTLS/Xray-core.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8bfdc0d449cf1bb4b2c580fe8c8509a43d1516a02d121a3f57442e708eb7ceec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "102f3ba48997fe8224dd87310cc22011a83f9451a78d64c8d911cc7760847cae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "102f3ba48997fe8224dd87310cc22011a83f9451a78d64c8d911cc7760847cae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "102f3ba48997fe8224dd87310cc22011a83f9451a78d64c8d911cc7760847cae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e2e4de28afd8aa64113ce1ecfd8a1c30d8f747312790f6b1c4b9082b13803f71"
    sha256 cellar: :any,                 x86_64_linux:      "9ffd9f6c4c16101399109aee3923ab8f6fcf7313ae82117e58b5ac81151f75a3"
  end

  depends_on "go" => :build

  resource "geoip" do
    url "https://github.com/XTLS/Xray-rules-dat/releases/download/20261230232635/geoip-lite.dat"
    version "20261230232635"
    sha256 "f8a878c3a74a6331f1887f4fa96cd0743ba1e94452453683a1cb1df9bd8545a3"

    livecheck do
      url :url
    end
  end

  resource "geosite" do
    url "https://github.com/XTLS/Xray-rules-dat/releases/download/20261230232635/geosite.dat"
    version "20261230232635"
    sha256 "e7008b1fbbda6005716429556c9331afa119d282af093b4bc906c8666ca6ae46"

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
