class Solargraph < Formula
  desc "Ruby language server"
  homepage "https://solargraph.org"
  # Must be git, because solargraph.gemspec uses git ls-files
  url "https://github.com/castwide/solargraph.git",
      tag:      "v0.63.0",
      revision: "841781eb554d69608c998567c51b8bd87a640d8c"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "89fa352f23c25c86999453c6c08b04b44ca7e4ae06a72595ff61526caa00bb87"
    sha256 cellar: :any, arm64_golden_gate: "9aa5c9650881258fdc58f08a7e1b149ca40f174da40777fefcaaa1274e218b9c"
    sha256 cellar: :any, arm64_tahoe:       "c12ee44b5e891fe81a5fe459ebac6e89c54df2e7b4ac79b43ba05e27888d5dc9"
    sha256 cellar: :any, arm64_sequoia:     "f4dd09e85d3427a4f12a1dd4377a1449e9cfb2cd797f207cef44a27ef9030930"
    sha256 cellar: :any, arm64_linux:       "b4c31f664a8f25d5da147c1bc131c5779e9dc7b6d38e1b9877a906cedcce952f"
    sha256 cellar: :any, x86_64_linux:      "31eac4c48b9f004880d29b3784b5543c2b87625cad52c0ecb3d81b21956325ad"
  end

  depends_on "pkgconf" => :build
  depends_on "ruby"
  depends_on "xz"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # List with `gem install --cooldown 1 --platform ruby --explain solargraph -v #{version}`
  resource "ast" do
    url "https://rubygems.org/downloads/ast-2.4.3.gem"
    sha256 "954615157c1d6a382bc27d690d973195e79db7f55e9765ac7c481c60bdb4d383"
  end

  resource "backport" do
    url "https://rubygems.org/downloads/backport-1.2.0.gem"
    sha256 "912c7dfdd9ee4625d013ddfccb6205c3f92da69a8990f65c440e40f5b2fc7f75"
  end

  resource "benchmark" do
    url "https://rubygems.org/downloads/benchmark-0.5.0.gem"
    sha256 "465df122341aedcb81a2a24b4d3bd19b6c67c1530713fd533f3ff034e419236c"
  end

  resource "bundler" do
    url "https://rubygems.org/downloads/bundler-4.1.0.gem"
    sha256 "d7b7a797b988e544a0677a9c6ed78146f2f63d05ae1af8bc7d9426cf88b46377"
  end

  resource "commander" do
    url "https://rubygems.org/downloads/commander-5.0.0.gem"
    sha256 "22ca42866ce5ed1a7f3e9a9c831a23d03b75b3743c7ad0302c3cbcd9eb5f257d"
  end

  resource "diff-lcs" do
    url "https://rubygems.org/downloads/diff-lcs-1.6.2.gem"
    sha256 "9ae0d2cba7d4df3075fe8cd8602a8604993efc0dfa934cff568969efb1909962"
  end

  resource "erb" do
    url "https://rubygems.org/downloads/erb-6.0.7.gem"
    sha256 "c5ca6dc25b0ef974a44dc8f59fe847577122483b1968a38dec305c60bf91ee92"
  end

  resource "highline" do
    url "https://rubygems.org/downloads/highline-3.0.1.gem"
    sha256 "ca18b218fd581b1fae832f89bfeaf2b34d3a93429c44fd4411042ffce286f009"
  end

  resource "jaro_winkler" do
    url "https://rubygems.org/downloads/jaro_winkler-1.7.1.gem"
    sha256 "190a7da5ebb001e1a7726dc939bfae59260d61162bd44f256fb48892533fec49"
  end

  resource "json" do
    url "https://rubygems.org/downloads/json-2.18.3.gem"
    sha256 "927f21e6c49a5ed5bcc9fbe142fefb3a685a0f69520e0cb9601454e41d737033"
  end

  resource "kramdown" do
    url "https://rubygems.org/downloads/kramdown-2.6.1.gem"
    sha256 "fbef3479b69c875aacb118dde77a40d6cc3a91e2c1d505a4c3f3f9e92d142641"
  end

  resource "kramdown-parser-gfm" do
    url "https://rubygems.org/downloads/kramdown-parser-gfm-1.1.0.gem"
    sha256 "fb39745516427d2988543bf01fc4cf0ab1149476382393e0e9c48592f6581729"
  end

  resource "language_server-protocol" do
    url "https://rubygems.org/downloads/language_server-protocol-3.17.0.6.gem"
    sha256 "5ef2c0c138f8267e1bc631d3328347d354f96724b0af22f2c79516120443b7f0"
  end

  resource "lint_roller" do
    url "https://rubygems.org/downloads/lint_roller-1.1.0.gem"
    sha256 "2c0c845b632a7d172cb849cc90c1bce937a28c5c8ccccb50dfd46a485003cc87"
  end

  resource "logger" do
    url "https://rubygems.org/downloads/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  resource "mini_portile2" do
    url "https://rubygems.org/downloads/mini_portile2-2.8.9.gem"
    sha256 "0cd7c7f824e010c072e33f68bc02d85a00aeb6fce05bb4819c03dfd3c140c289"
  end

  resource "nokogiri" do
    url "https://rubygems.org/downloads/nokogiri-1.19.7.gem"
    sha256 "abe94507c54cb18f872777b16bdca4aad32b1abdc4c52fe843f1c80fbdf992b8"
  end

  resource "observer" do
    url "https://rubygems.org/downloads/observer-0.1.2.gem"
    sha256 "d8a3107131ba661138d748e7be3dbafc0d82e732fffba9fccb3d7829880950ac"
  end

  resource "open3" do
    url "https://rubygems.org/downloads/open3-0.2.1.gem"
    sha256 "8e2d7d2113526351201438c1aa35c8139f0141c9e8913baa007c898973bf3952"
  end

  resource "ostruct" do
    url "https://rubygems.org/downloads/ostruct-0.6.3.gem"
    sha256 "95a2ed4a4bd1d190784e666b47b2d3f078e4a9efda2fccf18f84ddc6538ed912"
  end

  resource "parallel" do
    url "https://rubygems.org/downloads/parallel-2.3.0.gem"
    sha256 "f75a3e904101ce6a1ccb6b8dc800cbafd42166d83330192438dcf29395167a6f"
  end

  resource "parlour" do
    url "https://rubygems.org/downloads/parlour-9.1.2.gem"
    sha256 "446ce24243e125f0e8c4f9b5722c3b86063d42d8b106c847a7d73a8cc693c382"
  end

  resource "parser" do
    url "https://rubygems.org/downloads/parser-3.3.14.0.gem"
    sha256 "62f8f76af7b919425ee2d811880e9dcb8011ab40bfd59970dfb583141697e58f"
  end

  resource "prism" do
    url "https://rubygems.org/downloads/prism-2.3.0.gem"
    sha256 "1a12f07cfc8627ae13036759d3b02347752badaadd596a2e98b88d12f38d3ad3"
  end

  resource "racc" do
    url "https://rubygems.org/downloads/racc-1.8.1.gem"
    sha256 "4a7f6929691dbec8b5209a0b373bc2614882b55fc5d2e447a21aaa691303d62f"
  end

  resource "rainbow" do
    url "https://rubygems.org/downloads/rainbow-3.1.1.gem"
    sha256 "039491aa3a89f42efa1d6dec2fc4e62ede96eb6acd95e52f1ad581182b79bc6a"
  end

  resource "rbs" do
    url "https://rubygems.org/downloads/rbs-4.3.0.gem"
    sha256 "b8d2b93b10b13599251ffc47545773b10856ca42be83b1339c743e28ed4c9ee0"
  end

  resource "rdoc" do
    url "https://rubygems.org/downloads/rdoc-8.1.0.gem"
    sha256 "befc37880a5cfd36dcb176c748b5fd5ee39dd3536a75e81824e4972ce230f60a"
  end

  resource "regexp_parser" do
    url "https://rubygems.org/downloads/regexp_parser-2.13.4.gem"
    sha256 "1d0547814f57e6f00946957bd0ca201bc42f42cfb08eee89df60998aedcd8a3b"
  end

  resource "reverse_markdown" do
    url "https://rubygems.org/downloads/reverse_markdown-3.1.0.gem"
    sha256 "7fc569f3708a90ca3d6661e419d9d1233d57eef5a5b59eb1347c24e6a6b988a4"
  end

  resource "rexml" do
    url "https://rubygems.org/downloads/rexml-3.4.4.gem"
    sha256 "19e0a2c3425dfbf2d4fc1189747bdb2f849b6c5e74180401b15734bc97b5d142"
  end

  resource "rubocop" do
    url "https://rubygems.org/downloads/rubocop-1.93.0.gem"
    sha256 "cb675628d17fe21dfab42f84848040ca2785c22ee4df41c888bfc404f3e74684"
  end

  resource "rubocop-ast" do
    url "https://rubygems.org/downloads/rubocop-ast-1.54.0.gem"
    sha256 "11f7cadec54e593e905b1bb78f2b28bdd4b8e13b34cb82fe49c876e3dd5008c1"
  end

  resource "ruby-progressbar" do
    url "https://rubygems.org/downloads/ruby-progressbar-1.13.0.gem"
    sha256 "80fc9c47a9b640d6834e0dc7b3c94c9df37f08cb072b7761e4a71e22cff29b33"
  end

  resource "sorbet-runtime" do
    url "https://rubygems.org/downloads/sorbet-runtime-0.6.13796.gem"
    sha256 "47dce23b12e12c10b3ee907c85f5d88c9e1bd4652155f9d2f8e02b5b92e4eda9"
  end

  resource "sord" do
    url "https://rubygems.org/downloads/sord-7.1.0.gem"
    sha256 "e02fd59294da520e50cea80a07fb9bc93db709c552d055871379ae8d8e87601f"
  end

  resource "thor" do
    url "https://rubygems.org/downloads/thor-1.5.0.gem"
    sha256 "e3a9e55fe857e44859ce104a84675ab6e8cd59c650a49106a05f55f136425e73"
  end

  resource "tilt" do
    url "https://rubygems.org/downloads/tilt-2.10.0.gem"
    sha256 "b8c832e193e7e1c70a05d1c7154702499982d383c510c89d53127be468bba4f7"
  end

  resource "tsort" do
    url "https://rubygems.org/downloads/tsort-0.2.0.gem"
    sha256 "9650a793f6859a43b6641671278f79cfead60ac714148aabe4e3f0060480089f"
  end

  resource "unicode-display_width" do
    url "https://rubygems.org/downloads/unicode-display_width-3.3.0.gem"
    sha256 "4b7aa66a4b11db50f6f7e98411215cd0dd10eaecb665d36eec5bcacb3fa0b613"
  end

  resource "unicode-emoji" do
    url "https://rubygems.org/downloads/unicode-emoji-4.3.0.gem"
    sha256 "11c02fa73290378c066bb0562cd4c87d8e1b706fbbe0059ca12746a4244de8ce"
  end

  resource "yard" do
    url "https://rubygems.org/downloads/yard-0.9.47.gem"
    sha256 "5da92c42b3846ba34185dc70c78d3be5396d2d62f59521b59674e65a1c33af1f"
  end

  resource "yard-activesupport-concern" do
    url "https://rubygems.org/downloads/yard-activesupport-concern-0.0.1.gem"
    sha256 "be790cb0efc23e2e87677063598ac8b743586154657bbd9655a7f03ce78390ef"
  end

  resource "yard-solargraph" do
    url "https://rubygems.org/downloads/yard-solargraph-0.1.0.gem"
    sha256 "a19a4619c942181a618fb9458970a9d2534cf7fda69fc43949629a7948a5930e"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      args = ["--ignore-dependencies", "--no-document", "--install-dir", libexec]
      args += ["--", "--use-system-libraries"] if r.name == "nokogiri"
      system "gem", "install", r.cached_download, *args
    end

    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"
    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    require "open3"

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON

    Open3.popen3(bin/"solargraph", "stdio") do |stdin, stdout, _, _|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      sleep 3
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
