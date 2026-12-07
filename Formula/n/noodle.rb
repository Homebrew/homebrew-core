class Noodle < Formula
  desc "Terminal REST client with file-based collections"
  homepage "https://noodlerest.dev"
  url "https://github.com/noodle-rest/noodle/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "4728425c381eeb0b173d2c26ddca1a096ac547f4060c33be2da176d169fabc5e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ef88eb268a7304b34b7a4932afc57c89fea82efafa6e51bb083a6c2fccbb6cab"
    sha256 arm64_golden_gate: "b7d63e6a9558dbefec21919e8eafcd9cd4701a6c54b2c2a7c868bca60e798428"
    sha256 arm64_tahoe:       "8d84ec8e0d51e0f3099daaef3bfcc07cda9cf9eabb05cc77ab63b037672b3a8c"
    sha256 arm64_sequoia:     "3fc682c449d0eb855c139f875e689aac5171c1f97b5dea63ddf68f8e60560c14"
    sha256 arm64_linux:       "2aafee44f8431f9a4837a654f173e9f8635ef9aecc9b02297eb6ea0777f0b399"
    sha256 x86_64_linux:      "5f7bf6171514a4cc873ce9b9a08d800aa1587e76d7dafcccfc8c06ec0ed30383"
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
