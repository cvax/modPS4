package red.game.witcher3.menus.photomode 
{
    import flash.display.MovieClip;
	import scaleform.clik.core.UIComponent;

    public class PhotomodeThirdsLines extends UIComponent
	{
        public var m_leftLine : MovieClip;
        public var m_rightLine : MovieClip;
        public var m_topLine : MovieClip;
        public var m_bottomLine : MovieClip;

        private var m_totalWidth;
        private var m_totalHeight;

        //original aspect ratio set
        public function SetFullscreenAspectRatio(width : int, height : int) : void
        {
            var ratio : Number = Number(width)/Number(height);

            m_totalWidth = 1920;
            m_totalHeight = 1080;

            if (ratio < 16/9)
            {
                // Extend vertically
                m_totalWidth = 1920;
                m_totalHeight = 1920 / ratio;
            }
            else if (ratio > 16/9)
            {
                // Extend horizontally
                m_totalWidth = 1080 * ratio;
                m_totalHeight = 1080;
            }

            m_leftLine.width = m_rightLine.width = m_totalWidth;
            m_leftLine.height = m_rightLine.height = 1;
            m_topLine.width = m_bottomLine.width = 1;
            m_topLine.height = m_bottomLine.height = m_totalHeight;
            m_rightLine.x = m_leftLine.x = -m_totalWidth / 2;
            m_topLine.y = m_bottomLine.y = -m_totalHeight / 2;

            SetLinesAspectRatio(width,height);
        }

        public function SetLinesAspectRatio(width:int, height:int):void
        {
            if(width / height > m_totalWidth / m_totalHeight)
			{
				height = m_totalWidth * height / width;
				width = m_totalWidth;
			}
			else
			{
				width = m_totalHeight * width / height;
				height = m_totalHeight;
			}

            m_leftLine.y = -height / 6;
            m_rightLine.y = height / 6;
            m_topLine.x = -width / 6;
            m_bottomLine.x = width / 6;
        }
    }
}