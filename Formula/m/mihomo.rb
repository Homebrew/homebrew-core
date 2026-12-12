class Mihomo < Formula
  desc "Another rule-based tunnel in Go, formerly known as ClashMeta"
  homepage "https://wiki.metacubex.one"
  url "https://github.com/MetaCubeX/mihomo/archive/refs/tags/v1.19.35.tar.gz"
  sha256 "e12ba99db5c0d551c32d1701e86e06827942c2e87e675570cdcffacc08fa5647"
  license "GPL-3.0-or-later"
  head "https://github.com/MetaCubeX/mihomo.git", branch: "main"

  bottle do
    manifest_sha256 "d2a45948102c08558127bee312ce3a4463e1a865f150f0190fea970f19b060e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69ea635a71b952d7d91787d234346012c02fc343993bc20109c64b799e3ac6d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc7b4b6fad9e6687ffbefb46be97c2cd194fa8bacd0d5f8fdbc838291555be98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "277d03bcf9dec4dc30b38758b52dd9d1a0025935695066de14340043bd8a712a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f99a8a4c3e0202df983513dedf50c0df6a6055ad9e0f1a7593ba2915d9f36d6d"
    sha256 cellar: :any,                 x86_64_linux:      "57f5498aa52aa2ad72bc1178b709459fa3c6aab569fbdf6b9281f5ae6f4c6524"
  end

  depends_on "go" => :build

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -buildid=
      -X "github.com/metacubex/mihomo/constant.Version=#{version}"
      -X "github.com/metacubex/mihomo/constant.BuildTime=#{time.iso8601}"
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "with_gvisor")

    (buildpath/"config.yaml").write <<~YAML
      # Document: https://wiki.metacubex.one/config/
      mixed-port: 7890
    YAML
    pkgetc.install "config.yaml"
  end

  def caveats
    <<~EOS
      You need to customize #{etc}/mihomo/config.yaml.
    EOS
  end

  service do
    run [opt_bin/"mihomo", "-d", etc/"mihomo"]
    keep_alive true
    working_dir etc/"mihomo"
    log_path var/"log/mihomo.log"
    error_log_path var/"log/mihomo.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mihomo -v")

    (testpath/"mihomo/config.yaml").write <<~YAML
      mixed-port: #{free_port}
    YAML
    system bin/"mihomo", "-t", "-d", testpath/"mihomo"
  end
end
