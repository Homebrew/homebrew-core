class Cocoapods < Formula
  desc "Dependency manager for Cocoa projects"
  homepage "https://cocoapods.org/"
  url "https://github.com/CocoaPods/CocoaPods/archive/refs/tags/1.17.0.tar.gz"
  sha256 "1a3e63e815e61ad7661326d6e6ba2593328a596ceb94953d4388e3fe01e27f90"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "a7fafac0fed3e8cbb43055fbf447a81339276765e6b0e4c792f930691ab1b34f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "518d2ab4921ca19bd794420c1f8994697851facb47c26087f36f80f64810e1ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "518d2ab4921ca19bd794420c1f8994697851facb47c26087f36f80f64810e1ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "518d2ab4921ca19bd794420c1f8994697851facb47c26087f36f80f64810e1ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87dca6923355e6b2c4f98a731c003cb9420ec05d16667bea1d725a351ba359cd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2e0a3e351b9d567c6646cbc8ae491e34af42b7c434cbca33a2a02ad79eb63d39"
  end

  depends_on "pkgconf" => :build
  depends_on "ruby"
  uses_from_macos "libffi"

  # Using bundle to install Gemfile.lock dependencies results in failure from cocoapods-core
  # List with `gem install --cooldown 1 --platform ruby --explain cocoapods -v #{version}`
  resource "activesupport" do
    url "https://rubygems.org/downloads/activesupport-7.2.4.gem"
    sha256 "b97027b31e111675dba67b86edcd589acc25a0dddf8eecacca18d33a703a0788"
  end

  resource "addressable" do
    url "https://rubygems.org/downloads/addressable-2.10.0.gem"
    sha256 "5e13b9c001adf01dd65ad6e0d2a91d2bc07885c0ff2b83f48cbcd95e08d9de62"
  end

  resource "algoliasearch" do
    url "https://rubygems.org/downloads/algoliasearch-1.27.5.gem"
    sha256 "26c1cddf3c2ec4bd60c148389e42702c98fdac862881dc6b07a4c0b89ffec853"
  end

  resource "atomos" do
    url "https://rubygems.org/downloads/atomos-0.1.3.gem"
    sha256 "7d43b22f2454a36bace5532d30785b06de3711399cb1c6bf932573eda536789f"
  end

  resource "base64" do
    url "https://rubygems.org/downloads/base64-0.3.0.gem"
    sha256 "27337aeabad6ffae05c265c450490628ef3ebd4b67be58257393227588f5a97b"
  end

  resource "benchmark" do
    url "https://rubygems.org/downloads/benchmark-0.5.0.gem"
    sha256 "465df122341aedcb81a2a24b4d3bd19b6c67c1530713fd533f3ff034e419236c"
  end

  resource "bigdecimal" do
    url "https://rubygems.org/downloads/bigdecimal-4.0.1.gem"
    sha256 "8b07d3d065a9f921c80ceaea7c9d4ae596697295b584c296fe599dd0ad01c4a7"
  end

  resource "CFPropertyList" do
    url "https://rubygems.org/downloads/CFPropertyList-3.0.8.gem"
    sha256 "2c99d0d980536d3d7ab252f7bd59ac8be50fbdd1ff487c98c949bb66bb114261"
  end

  resource "claide" do
    url "https://rubygems.org/downloads/claide-1.1.0.gem"
    sha256 "6d3c5c089dde904d96aa30e73306d0d4bd444b1accb9b3125ce14a3c0183f82e"
  end

  resource "cocoapods-core" do
    url "https://rubygems.org/downloads/cocoapods-core-1.17.0.gem"
    sha256 "a9e3d0dd36ab1b48935236d77a15cad9171217f13c6010c8e2ae3c0f455daf5b"
  end

  resource "cocoapods-deintegrate" do
    url "https://rubygems.org/downloads/cocoapods-deintegrate-1.0.5.gem"
    sha256 "517c2a448ef563afe99b6e7668704c27f5de9e02715a88ee9de6974dc1b3f6a2"
  end

  resource "cocoapods-downloader" do
    url "https://rubygems.org/downloads/cocoapods-downloader-2.1.gem"
    sha256 "bb6ebe1b3966dc4055de54f7a28b773485ac724fdf575d9bee2212d235e7b6d1"
  end

  resource "cocoapods-plugins" do
    url "https://rubygems.org/downloads/cocoapods-plugins-1.0.0.gem"
    sha256 "725d17ce90b52f862e73476623fd91441b4430b742d8a071000831efb440ca9a"
  end

  resource "cocoapods-search" do
    url "https://rubygems.org/downloads/cocoapods-search-1.0.1.gem"
    sha256 "1b133b0e6719ed439bd840e84a1828cca46425ab73a11eff5e096c3b2df05589"
  end

  resource "cocoapods-trunk" do
    url "https://rubygems.org/downloads/cocoapods-trunk-1.6.0.gem"
    sha256 "5f5bda8c172afead48fa2d43a718cf534b1313c367ba1194cebdeb9bfee9ed31"
  end

  resource "cocoapods-try" do
    url "https://rubygems.org/downloads/cocoapods-try-1.2.0.gem"
    sha256 "145b946c6e7747ed0301d975165157951153d27469e6b2763c83e25c84b9defe"
  end

  resource "colored2" do
    url "https://rubygems.org/downloads/colored2-3.1.2.gem"
    sha256 "b13c2bd7eeae2cf7356a62501d398e72fde78780bd26aec6a979578293c28b4a"
  end

  resource "concurrent-ruby" do
    url "https://rubygems.org/downloads/concurrent-ruby-1.3.8.gem"
    sha256 "b2f1be836e968ccc78ccfce277ea79c72a88633f22306782c16ff23fb415d1e1"
  end

  resource "connection_pool" do
    url "https://rubygems.org/downloads/connection_pool-2.5.5.gem"
    sha256 "e54ff92855753df1fd7c59fa04a398833355f27dd14c074f8c83a05f72a716ad"
  end

  resource "drb" do
    url "https://rubygems.org/downloads/drb-2.2.3.gem"
    sha256 "0b00d6fdb50995fe4a45dea13663493c841112e4068656854646f418fda13373"
  end

  resource "ethon" do
    url "https://rubygems.org/downloads/ethon-0.19.2.gem"
    sha256 "805717b6d0e6221e8a1d654270e839709846219df2e326d59642f595ae6de7b2"
  end

  resource "ffi" do
    url "https://rubygems.org/downloads/ffi-1.17.4.gem"
    sha256 "bcd1642e06f0d16fc9e09ac6d49c3a7298b9789bcb58127302f934e437d60acf"
  end

  resource "fourflusher" do
    url "https://rubygems.org/downloads/fourflusher-2.3.1.gem"
    sha256 "1b3de61c7c791b6a4e64f31e3719eb25203d151746bb519a0292bff1065ccaa9"
  end

  resource "fuzzy_match" do
    url "https://rubygems.org/downloads/fuzzy_match-2.0.4.gem"
    sha256 "b5de4f95816589c5b5c3ad13770c0af539b75131c158135b3f3bbba75d0cfca5"
  end

  resource "gh_inspector" do
    url "https://rubygems.org/downloads/gh_inspector-1.1.3.gem"
    sha256 "04cca7171b87164e053aa43147971d3b7f500fcb58177698886b48a9fc4a1939"
  end

  resource "httpclient" do
    url "https://rubygems.org/downloads/httpclient-2.11.0.gem"
    sha256 "9ebadb93fa2815f1916932546db49dc03e85902af04deb2c4a6ddf7bbd54ea89"
  end

  resource "i18n" do
    url "https://rubygems.org/downloads/i18n-1.15.2.gem"
    sha256 "00f9eb62412fe593b2a65a97daa75300d37abb8f7202ec748e94b6d46a9dd1b5"
  end

  resource "json" do
    url "https://rubygems.org/downloads/json-2.18.3.gem"
    sha256 "927f21e6c49a5ed5bcc9fbe142fefb3a685a0f69520e0cb9601454e41d737033"
  end

  resource "logger" do
    url "https://rubygems.org/downloads/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  resource "minitest" do
    url "https://rubygems.org/downloads/minitest-5.27.0.gem"
    sha256 "2d3b17f8a36fe7801c1adcffdbc38233b938eb0b4966e97a6739055a45fa77d5"
  end

  resource "molinillo" do
    url "https://rubygems.org/downloads/molinillo-0.8.0.gem"
    sha256 "efbff2716324e2a30bccd3eba1ff3a735f4d5d53ffddbc6a2f32c0ca9433045d"
  end

  resource "mutex_m" do
    url "https://rubygems.org/downloads/mutex_m-0.3.0.gem"
    sha256 "cfcb04ac16b69c4813777022fdceda24e9f798e48092a2b817eb4c0a782b0751"
  end

  resource "nanaimo" do
    url "https://rubygems.org/downloads/nanaimo-0.4.0.gem"
    sha256 "faf069551bab17f15169c1f74a1c73c220657e71b6e900919897a10d991d0723"
  end

  resource "nap" do
    url "https://rubygems.org/downloads/nap-1.2.0.gem"
    sha256 "fdb4fd0de5509edca600b471570d00ce90745c9c06dc7d877efb513401953051"
  end

  resource "netrc" do
    url "https://rubygems.org/downloads/netrc-0.11.0.gem"
    sha256 "de1ce33da8c99ab1d97871726cba75151113f117146becbe45aa85cb3dabee3f"
  end

  resource "nkf" do
    url "https://rubygems.org/downloads/nkf-0.2.0.gem"
    sha256 "fbc151bda025451f627fafdfcb3f4f13d0b22ae11f58c6d3a2939c76c5f5f126"
  end

  resource "public_suffix" do
    url "https://rubygems.org/downloads/public_suffix-4.0.7.gem"
    sha256 "8be161e2421f8d45b0098c042c06486789731ea93dc3a896d30554ee38b573b8"
  end

  resource "rexml" do
    url "https://rubygems.org/downloads/rexml-3.4.4.gem"
    sha256 "19e0a2c3425dfbf2d4fc1189747bdb2f849b6c5e74180401b15734bc97b5d142"
  end

  resource "ruby-macho" do
    url "https://rubygems.org/downloads/ruby-macho-4.1.0.gem"
    sha256 "23dab37f7de0fe1e14f3bfa73bebc423ae8cd1d4fdb3e5585abc45a841eca920"
  end

  resource "securerandom" do
    url "https://rubygems.org/downloads/securerandom-0.4.1.gem"
    sha256 "cc5193d414a4341b6e225f0cb4446aceca8e50d5e1888743fac16987638ea0b1"
  end

  resource "typhoeus" do
    url "https://rubygems.org/downloads/typhoeus-1.8.0.gem"
    sha256 "c196d607908bc3350a191af673c24cf3ce6052c5ab0f6d485e55b3b36a28b421"
  end

  resource "tzinfo" do
    url "https://rubygems.org/downloads/tzinfo-2.0.6.gem"
    sha256 "8daf828cc77bcf7d63b0e3bdb6caa47e2272dcfaf4fbfe46f8c3a9df087a829b"
  end

  resource "xcodeproj" do
    url "https://rubygems.org/downloads/xcodeproj-1.28.1.gem"
    sha256 "6f12670f00739d9817ca27ac89d6ef01cc86050e22a0bc08a3131487e5b5cddc"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies", "--no-document", "--install-dir", libexec
    end

    system "gem", "build", "cocoapods.gemspec"
    system "gem", "install", "--ignore-dependencies", "cocoapods-#{version}.gem"
    # Other executables don't work currently.
    bin.install libexec/"bin/pod", libexec/"bin/xcodeproj"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    system bin/"pod", "list"
  end
end
