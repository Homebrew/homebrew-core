class Apprise < Formula
  include Language::Python::Virtualenv

  desc "Send notifications from the command-line to popular notification services"
  homepage "https://pypi.org/project/apprise/"
  url "https://files.pythonhosted.org/packages/01/d0/caa259bd0348642ac28a09a194b38c2f79fa196542f35da4695941f99e36/apprise-2.5.0.tar.gz"
  sha256 "e7c402ddb000ad06ec35a1859bb2a25dfe63a3fc202237b059f070f8a7b15de1"
  license "BSD-3-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "90e3361fb6c65fd7fc82b9b068365f3c42a50f24badc245d26c4403f47107985"
    sha256 cellar: :any, arm64_golden_gate: "fc6a6d55d5292c9db9737cd61c10ffc530e12bd6911dee156fa347e8fa087dcc"
    sha256 cellar: :any, arm64_tahoe:       "98f72bcc32cf9e7eacc549fd9fe7d1e2ee5977ad3b1fff2aae31a0aa40f32674"
    sha256 cellar: :any, arm64_sequoia:     "8fd80b8d365a644f39632ff80502553623c6115c987602d17dc5f507731b15f2"
    sha256 cellar: :any, arm64_linux:       "abec28e115f75019fa42111f475f302d216325beeb2100c49114109511005b92"
    sha256 cellar: :any, x86_64_linux:      "ed2e2c28ec126afba7317bc89291a16f7495ce946767d18fc8b2964eb2acf6c0"
  end

  depends_on "pkgconf" => :build
  depends_on "certifi"
  depends_on "hidapi"
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages extra_packages: "hidapi", exclude_packages: "certifi"

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "hidapi" do
    url "https://files.pythonhosted.org/packages/c0/9a/ee9ba032dd4461652ed0e4b58db9da04a6747f79a5841a0c0fc5ae1def67/hidapi-0.16.0.tar.gz"
    sha256 "b5c05863d2beacd47a859b2ea161852e5b7e08ef18430fe8f305ec5283132cdc"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "markdown" do
    url "https://files.pythonhosted.org/packages/5e/95/13b149762bf89b86124cb1938b248dcc7419b6bd0fedc4383704d61fac75/markdown-3.11.5.tar.gz"
    sha256 "83f67474e06186dd2e60ff10c324dcdb90342479a83d9d16413b39ab3e4899d8"
  end

  resource "oauthlib" do
    url "https://files.pythonhosted.org/packages/33/17/2bb072de0b990303c985f26869fd47bb179024a051f47e7f9d208eb92f8e/oauthlib-4.0.1.tar.gz"
    sha256 "3d73febdb6faa00f277c81fb04be7b7586fb96fc3b7f0b9c772dada69a25ede7"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-oauthlib" do
    url "https://files.pythonhosted.org/packages/42/f2/05f29bc3913aea15eb670be136045bf5c5bbf4b99ecb839da9b422bb2c85/requests-oauthlib-2.0.0.tar.gz"
    sha256 "b3dffaebd884d8cd778494369603a9e7b58d29111bf6b41bdc2dcd87203af4e9"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! :build

  def install
    ENV["HIDAPI_SYSTEM_HIDAPI"] = ENV["HIDAPI_WITH_LIBUSB"] = "1"
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"apprise", shell_parameter_format: :click)
  end

  test do
    # Check that the blink(1) plugin is enabled without requiring USB hardware.
    assert_match "blink1://", shell_output("#{bin}/apprise --details")

    # Setup a custom notifier that can be passed in as a plugin
    file = testpath/"brewtest_notifier.py"
    file.write <<~PYTHON
      from apprise.decorators import notify

      @notify(on="brewtest")
      def my_wrapper(body, title, *args, **kwargs):
        # A simple test - print to screen
        print("{}: {}".format(title, body))
    PYTHON

    charset = Array("A".."Z") + Array("a".."z") + Array(0..9)
    title = charset.sample(32).join
    body = charset.sample(256).join

    # Run the custom notifier and make sure the output matches the expected value
    assert_match "#{title}: #{body}",
      shell_output("#{bin}/apprise -P \"#{file}\" -t \"#{title}\" -b \"#{body}\" \"brewtest://\" 2>&1")
  end
end
