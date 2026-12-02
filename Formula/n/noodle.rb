class Noodle < Formula
  desc "Terminal REST client with file-based collections"
  homepage "https://noodlerest.dev"
  url "https://github.com/noodle-rest/noodle/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "e9f1e86c6da4b5d13a00e77ee4c94b47e0c0e955bbb6a1290137fadfac6776aa"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "a85a10c1d3d65bbf5d6252c844d70b2b0b3908b2c589fb5b61d835330dedc786"
    sha256 arm64_golden_gate: "cee68d4fa8a0169def38769d55bed5190a9889f658e02c882f8970efcc299832"
    sha256 arm64_tahoe:       "0dc5f5c735f1396cb8d479972954c6a60c99ea0acb0a38a1bde14c8bf692f1dd"
    sha256 arm64_sequoia:     "984a77594536bf764c715bf8e88043db9997289c1ce82c84fc875c078c2f2732"
    sha256 arm64_linux:       "6e1ce18345b805305382048a7d9c81696816fb40af3e29d93f2962e2b1724b36"
    sha256 x86_64_linux:      "18a77acfef44708ad35f95fe1d21af7eecea15515a0e13fbf9f47c0516c995f7"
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
