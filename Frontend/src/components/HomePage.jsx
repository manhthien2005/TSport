import React, { useEffect, useRef, useState } from 'react';
import '../styles/HomePage.css';

function HomePage() {
  const videoRef = useRef(null);
  const [currentVideoIndex, setCurrentVideoIndex] = useState(0);
  const [currentSection, setCurrentSection] = useState(0);
  
  // Danh sách video
  const videoList = [
    "../videos/bg_1.mp4",
    "../videos/bg_2.mp4", 
    "../videos/bg_3.mp4"
  ];

  // Xử lý khi video kết thúc
  const handleVideoEnd = () => {
    setCurrentVideoIndex((prevIndex) => {
      const nextIndex = (prevIndex + 1) % videoList.length;
      console.log(`Switching to next video: ${nextIndex}`);
      return nextIndex;
    });
  };

  // Theo dõi section hiện tại khi scroll
  useEffect(() => {
    const handleScroll = () => {
      const scrollPosition = window.scrollY;
      const windowHeight = window.innerHeight;
      const newSection = Math.round(scrollPosition / windowHeight);
      
      if (newSection !== currentSection && newSection >= 0 && newSection < 4) {
        setCurrentSection(newSection);
      }
    };

    window.addEventListener('scroll', handleScroll);
    return () => window.removeEventListener('scroll', handleScroll);
  }, [currentSection]);

  // Video effect
  useEffect(() => {
    const videoElement = videoRef.current;
    
    if (videoElement) {
      const playCurrentVideo = () => {
        videoElement.load();
        videoElement.play()
          .then(() => {
            console.log(`Playing video ${currentVideoIndex + 1}/${videoList.length}`);
          })
          .catch(error => {
            console.log('Video autoplay failed:', error);
            videoElement.style.display = 'none';
          });
      };
      
      videoElement.addEventListener('ended', handleVideoEnd);
      playCurrentVideo();
      
      return () => {
        videoElement.removeEventListener('ended', handleVideoEnd);
      };
    }
  }, [currentVideoIndex, videoList, handleVideoEnd]);

  return (
    <div className="homepage">
      {/* Section Navigation Indicator */}
      <div className="section-indicator">
        {[0, 1, 2, 3].map((index) => (
          <span 
            key={index}
            className={`section-dot ${index === currentSection ? 'active' : ''}`}
            onClick={() => {
              setCurrentSection(index);
              const sections = document.querySelectorAll('.content-section, .hero-section');
              sections[index].scrollIntoView({ 
                behavior: 'smooth',
                block: 'start'
              });
            }}
          ></span>
        ))}
      </div>

      {/* Main Content */}
      <div className="homepage-content">
        {/* Section 1 */}
        <section className="content-section section-1" id="section1">
          <div className="section-content">
            <h2 className="section-title">Welcome Section</h2>
            <p className="section-description">
              Chào mừng đến với trang web của chúng tôi. Cuộn xuống để khám phá thêm.
            </p>
          </div>
        </section>

        {/* Hero Section - Video Background */}
        <section className="hero-section" id="hero">
          <div className="video-background">
            <video
              ref={videoRef}
              className="background-video"
              autoPlay
              muted
              playsInline
              preload="auto"
              onError={(e) => {
                console.log('Video loading error:', e);
                e.target.style.display = 'none';
                handleVideoEnd();
              }}
            >
              <source src={videoList[currentVideoIndex]} type="video/mp4"/>
              Your browser does not support the video tag.
            </video>
            
            {/* Video counter indicator */}
            <div className="video-indicator">
              {videoList.map((_, index) => (
                <span 
                  key={index} 
                  className={`indicator-dot ${index === currentVideoIndex ? 'active' : ''}`}
                  onClick={() => setCurrentVideoIndex(index)}
                ></span>
              ))}
            </div>
            
            <div className="video-fallback"></div>
            <div className="video-overlay"></div>
          </div>

          <div className="hero-text">
            <h1 className="hero-title">
              <span className="running-text">Step Into Innovation</span>
            </h1>
            <p className="hero-description">
              <span className="running-text delay-1">
                Discover our latest collection of shoes that blend comfort, style, and technology.
              </span>
            </p>
            <div className="hero-buttons">
              <button className="cta-button primary running-text delay-2">
                Shop Now
              </button>
              <button className="cta-button secondary running-text delay-3">
                Learn More
              </button>
            </div>
          </div>
        </section>

        {/* Section 2 */}
        <section className="content-section section-2" id="section2">
          <div className="section-content">
            <h2 className="section-title">Our Products</h2>
            <p className="section-description">
              Khám phá bộ sưu tập sản phẩm đa dạng của chúng tôi.
            </p>
          </div>
        </section>

        {/* Section 3 */}
        <section className="content-section section-3" id="section3">
          <div className="section-content">
            <h2 className="section-title">Contact Us</h2>
            <p className="section-description">
              Liên hệ với chúng tôi để được tư vấn và hỗ trợ.
            </p>
          </div>
        </section>
      </div>
    </div>
  );
}

export default HomePage;