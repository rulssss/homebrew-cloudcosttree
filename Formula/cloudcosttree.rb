class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.37/cloudcosttree-darwin-arm64"
      sha256 "5cc49976ca908e62a677bd729b9ff0d67c9304c27d5a75637f258edcb03a29eb"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.37/cloudcosttree-darwin-amd64"
      sha256 "9947c181756fe45ba64fa47e2cf56ed9a34ecd96e23869fc3dbad4a1c4753f8e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.37/cloudcosttree-linux-arm64"
      sha256 "0b9beb482bd06c92e06a6203d87eb6bd5cb29f05a5531bb9b1a7247685e68645"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.37/cloudcosttree-linux-amd64"
      sha256 "06c8af67849c0cc6a0449a1b6ca751210bfb0e95dea8941d34cdd164a0761d4d"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.37/prices.json"
    sha256 "ac33cd50e76ae5c48ab3b22e750410505de5abd6c6675002a8ad62e8f1741bed"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
