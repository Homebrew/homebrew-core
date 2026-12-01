class Noodle < Formula
  desc "Terminal REST client with file-based collections"
  homepage "https://noodlerest.dev"
  url "https://github.com/noodle-rest/noodle/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "9a05e5a1383817af87b07f680a91dc9b1dbcf8e570b604110a0a901becc8b328"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "77528487cf8566bd49a7410c732d62fe1d987edf8b1474972ea0d23d3803833d"
    sha256 arm64_golden_gate: "233b2765f031ac6a4d619cfc43ff3bb4ed4b13d6295d47a9458ec4b36d4ddc35"
    sha256 arm64_tahoe:       "67a08f5e8a32765f9ccc88417aa480075608508ca3161308693a75a4dd8263b7"
    sha256 arm64_sequoia:     "35bd24c51ff96464a4b50f465af2d77f4c0d29212731f692ed3215e19f4a75d9"
    sha256 arm64_linux:       "3f7ef2f5ec5dc5e7dc626ea5fc06c6d05b6dbc1eb25ea5cc776675471435246c"
    sha256 x86_64_linux:      "23e95515a3646c222ef37b2bb5afae3003f702ef9360cb5374677335b219c3b8"
  end

  depends_on "bun" => :build
  depends_on "zig" => :build

  on_linux do
    depends_on "icu4c@79"
  end

  resource "opentui" do
    url "https://github.com/anomalyco/opentui/archive/refs/tags/v0.9.0.tar.gz"
    sha256 "d341c779acf0ee265500fdddf74ab6704b95715dd918d0c019d0749a5b30be40"

    livecheck do
      url "https://raw.githubusercontent.com/noodle-rest/noodle/refs/tags/v#{LATEST_VERSION}/package.json"
      strategy :json do |json|
        json.dig("dependencies", "@opentui/core")
      end
    end
  end

  deny_network_access!

  def fetch
    ENV["BUN_INSTALL_CACHE_DIR"] = buildpath/"bun-cache"
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    ENV["BUN_INSTALL_CACHE_DIR"] = buildpath/"bun-cache"
    resource("opentui").stage(buildpath/"opentui")
    system "bun", "run", "build:homebrew",
           "--offline",
           "--opentui-source", buildpath/"opentui",
           "--zig", formula_opt_bin("zig")/"zig",
           "--cc", ENV.cc
    bin.install "noodle"
    pkgshare.install "LICENSE"
    pkgshare.install "opentui/LICENSE" => "LICENSE.opentui"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/noodle --version")
    system bin/"noodle", "collection", "create", "brew-test", "--output", testpath, "--json"
    collection = testpath/"brew-test"
    (collection/"probe.yml").write <<~YAML
      name: Probe
      method: GET
      url: http://127.0.0.1:1
      scripts:
        pre: |-
          await Promise.resolve();
          if (noodle.crypto.randomBytes(4, "hex").length !== 8)
            throw new Error("homebrew-crypto-failed");
          throw new Error("homebrew-quickjs-ok");
    YAML
    inspected = JSON.parse(shell_output("#{bin}/noodle collection inspect #{collection} --json"))
    assert_equal 2, inspected.fetch("data").fetch("requestCount")
    output = shell_output("#{bin}/noodle request run probe --collection #{collection} --noproxy --json", 1)
    result = JSON.parse(output).fetch("data").fetch("result")
    assert_equal ["script"], result.fetch("failureCategories")
    assert_equal "homebrew-quickjs-ok", result.fetch("scripts").fetch("results").first.fetch("error").fetch("message")
  end
end
