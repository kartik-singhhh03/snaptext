import { SoftwareApplicationJsonLd } from '@/components/JsonLd';
import { FAQAccordion } from '@/components/home/FAQAccordion';
import { FeatureGrid } from '@/components/home/FeatureGrid';
import { FinalCTA } from '@/components/home/FinalCTA';
import { HeroSection } from '@/components/home/HeroSection';
import { HowItWorks } from '@/components/home/HowItWorks';
import { PricingSection } from '@/components/home/PricingSection';
import { PrivacySection } from '@/components/home/PrivacySection';
import { ValueSection } from '@/components/home/ValueSection';
import { WaitlistSection } from '@/components/home/WaitlistSection';

export default function HomePage() {
  return (
    <>
      <SoftwareApplicationJsonLd />
      <HeroSection />
      <WaitlistSection />
      <ValueSection />
      <FeatureGrid />
      <HowItWorks />
      <PrivacySection />
      <PricingSection />
      <FAQAccordion />
      <WaitlistSection compact />
      <FinalCTA />
    </>
  );
}
