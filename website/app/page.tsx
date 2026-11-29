import {
  OrganizationJsonLd,
  SoftwareApplicationJsonLd,
  WebSiteJsonLd,
} from '@/components/JsonLd';
import { FAQAccordion } from '@/components/home/FAQAccordion';
import { FinalCTA } from '@/components/home/FinalCTA';
import { FounderSection } from '@/components/home/FounderSection';
import { HeroSection } from '@/components/home/HeroSection';
import { PricingSection } from '@/components/home/PricingSection';
import { PrivacySection } from '@/components/home/PrivacySection';
import { ScreenshotGallery } from '@/components/home/ScreenshotGallery';
import { StudentWorkflows } from '@/components/home/StudentWorkflows';
import { WaitlistSection } from '@/components/home/WaitlistSection';
import { WorkflowSection } from '@/components/home/WorkflowSection';
import { WorkspaceShowcase } from '@/components/home/WorkspaceShowcase';

export default function HomePage() {
  return (
    <>
      <OrganizationJsonLd />
      <WebSiteJsonLd />
      <SoftwareApplicationJsonLd />
      <HeroSection />
      <WorkspaceShowcase />
      <WorkflowSection />
      <StudentWorkflows />
      <ScreenshotGallery />
      <PrivacySection />
      <PricingSection />
      <WaitlistSection />
      <FAQAccordion />
      <FounderSection />
      <WaitlistSection compact />
      <FinalCTA />
    </>
  );
}
