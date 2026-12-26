package red.game.witcher3.menus.mainmenu
{
	import scaleform.clik.constants.NavigationCode;
	import scaleform.clik.core.UIComponent;
	import scaleform.clik.events.ButtonEvent;
	import scaleform.clik.events.InputEvent;
	import scaleform.clik.ui.InputDetails;
	import scaleform.clik.constants.InputValue;

	import flash.events.Event;
	import flash.events.GestureEvent;
	import flash.events.IOErrorEvent;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;	
	import flash.display.DisplayObject;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.display.MovieClip;
	import flash.net.URLRequest;
	import flash.system.ApplicationDomain;
	import flash.system.LoaderContext;
	import flash.system.System;
	import flash.text.TextField;
	import flash.utils.getDefinitionByName;
	import flash.utils.Timer;

	import red.core.constants.KeyCode;
	import red.core.events.GestureEventEx;
	import red.game.witcher3.controls.InputFeedbackButton;
	import red.game.witcher3.controls.ConditionalButton;
	import red.game.witcher3.constants.PlatformType;
	import red.game.witcher3.constants.EInputDeviceType;
	import red.game.witcher3.events.ControllerChangeEvent;
	import red.game.witcher3.managers.InputManager;
	import red.game.witcher3.menus.common.W3VideoObject;
	import red.game.witcher3.menus.common_menu.MenuHubTabListItem;
	import red.game.witcher3.menus.mainmenu.PatchNotesInfoBlock;
	import flash.events.TransformGestureEvent;
	import red.core.events.TransformGestureEventEx;
   
	public class SwitchFeaturesPopUp extends UIComponent
    {   
		private static const TAB_CIRCULAR_NAV			: 	Boolean = true;
		private static const TAB_INDEX_GYRO 			: 	int = 0;
		private static const TAB_INDEX_MOTION 			: 	int = 1;
		private static const TAB_INDEX_MOUSE 			: 	int = 2;
		private static const TAB_INDEX_TOUCH 			: 	int = 3;
		private static const TAB_INDEX_MAX				:	int = 3;

		public var tfSwitchFeatureDescription			: 	TextField;
		public var tfSwitchFeatureTitle					: 	TextField;
		public var tfSwitchFeatureDescriptionTitle		: 	TextField;
		public var tfSwitchFeatureClose					: 	TextField;

		public var mcInputFeedbackB						:	InputFeedbackButton;
		public var mcInputFeedbackLeftShoulder			:	InputFeedbackButton;
		public var mcInputFeedbackRightShoulder			:	InputFeedbackButton;
		public var mcLeftPCButton						:	ConditionalButton;
        public var mcRightPCButton						:	ConditionalButton;

		public var mcSwitchImage						:	MovieClip;

		public var mcSwitchTabListItem1					:	MenuHubTabListItem;
		public var mcSwitchTabListItem2					:	MenuHubTabListItem;
		public var mcSwitchTabListItem3					:	MenuHubTabListItem;
		public var mcSwitchTabListItem4					:	MenuHubTabListItem;

		public var mcVideoObject	 					:	W3VideoObject;

		private var _lastMouseOveredTab					:	MenuHubTabListItem;
		private var _currentSelectedTab					:	MenuHubTabListItem;
		private var _currentTabIdx						:	int;
		private var _tabList			 				:	Vector.<MenuHubTabListItem>;

		private var	_topmenuNameList	 				:	Array;
		private var _isOpen								:	Boolean;

        public function SwitchFeaturesPopUp()
		{
			_isOpen = true;
		}

		public function openSwitchFeaturePopUpMenu():void
		{
			if (_isOpen)
			{
				return;
			}

			stage.addEventListener( GestureEvent.GESTURE_TWO_FINGER_TAP, handleGestureTwoFingerTap, false, 9000, true );
			stage.addEventListener( TransformGestureEvent.GESTURE_SWIPE, handleGestureSwipe, false, 0, true );

			_isOpen = true;
			visible = true;

			updateSwitchFeatureTopMenu();

			// default tab reset (optional)
			_currentTabIdx = 0;
			selectTab( _currentTabIdx );
		}

		public function fillDataSwitchFeatureTabs(nameList:Array):void
		{
			_topmenuNameList = nameList;
			updateSwitchFeatureTopMenu();
		}
		
		public function handleInputNavigate( event : InputEvent ) : void
        {
            trace( "SwitchFeaturesPopUp::handleInputNavigate" );
            
            var details:InputDetails = event.details;
            var keyUp:Boolean = (details.value == InputValue.KEY_UP);
			var isSwitch2Mouser : Boolean = InputManager.getInstance().gamepadType == EInputDeviceType.IDT_Switch2_Mouser;

            if( keyUp && ((details.code == KeyCode.RIGHT) || (!isSwitch2Mouser && details.navEquivalent == NavigationCode.GAMEPAD_R1)) )
			{
				openNextTab();
				
			}
			else if( keyUp && ((details.code == KeyCode.LEFT) || (!isSwitch2Mouser && details.navEquivalent == NavigationCode.GAMEPAD_L1)) )
			{
				openPreviousTab();
			}
			else if( keyUp && (details.code == KeyCode.ESCAPE || details.navEquivalent == NavigationCode.GAMEPAD_B) )
			{
				handleCloseAction();
			}
        }

		public function isOpen() : Boolean
		{
			return _isOpen;
		}

		override protected function configUI():void
		{
			super.configUI();

            handleCloseAction();

			tfSwitchFeatureTitle.htmlText = "[[menu_panel_console_features_switch2_title]]";
			tfSwitchFeatureClose.htmlText = "[[panel_button_common_close]]";

			if (mcLeftPCButton)
			{
				mcLeftPCButton.visible = true;
				mcLeftPCButton.addEventListener( ButtonEvent.PRESS, openPreviousTab, false, 0, true );
				mcLeftPCButton.addEventListener( GestureEventEx.GESTURE_TAP, openPreviousTab, false, 0, true );
				mcLeftPCButton.showOnSwitch2Mouser = true;
			}
			if (mcRightPCButton)
			{
				mcRightPCButton.visible = true;
				mcRightPCButton.addEventListener( ButtonEvent.PRESS, openNextTab, false, 0, true );
				mcRightPCButton.addEventListener( GestureEventEx.GESTURE_TAP, openNextTab, false, 0, true );
				mcRightPCButton.showOnSwitch2Mouser = true;
			}

			if (mcInputFeedbackLeftShoulder)
			{
				mcInputFeedbackLeftShoulder.setDataFromStage( NavigationCode.GAMEPAD_L1, -1 );
				mcInputFeedbackLeftShoulder.addEventListener( GestureEventEx.GESTURE_TAP, openPreviousTab, false, 0, true );
				mcInputFeedbackLeftShoulder.showKeyboardIconOnSwitch2Mouser(true);
			}
			if (mcInputFeedbackRightShoulder)
			{
				mcInputFeedbackRightShoulder.setDataFromStage( NavigationCode.GAMEPAD_R1, -1 );
				mcInputFeedbackRightShoulder.addEventListener( GestureEventEx.GESTURE_TAP, openNextTab, false, 0, true );
				mcInputFeedbackRightShoulder.showKeyboardIconOnSwitch2Mouser(true);
			}
			if (mcInputFeedbackB)
			{
				mcInputFeedbackB.setDataFromStage( NavigationCode.GAMEPAD_B, -1 );
				mcInputFeedbackB.addEventListener( ButtonEvent.PRESS, handleCloseAction, false, 0, true );
				mcInputFeedbackB.addEventListener( GestureEventEx.GESTURE_TAP, handleCloseAction, false, 0, true );
			}

			setupTabList();

			InputManager.getInstance().addEventListener(ControllerChangeEvent.CONTROLLER_CHANGE, handleControllerChange, false, 0, true);
		}

		private function setupTabList():void
		{
			_tabList = new Vector.<MenuHubTabListItem>();

			_tabList.push(mcSwitchTabListItem1);
			_tabList.push(mcSwitchTabListItem2);
			_tabList.push(mcSwitchTabListItem3);
			_tabList.push(mcSwitchTabListItem4);

			for each ( var tabItem : MenuHubTabListItem in _tabList ) 
			{
				tabItem.isSmallTab = true;
				tabItem.noSafeUpperCase = true;

				tabItem.addEventListener( MouseEvent.MOUSE_OVER, handleTabListItemMouseOver, false, 0, true );
				tabItem.addEventListener( MouseEvent.MOUSE_OUT, handleTabListItemMouseOut, false, 0, true );
				tabItem.addEventListener( MouseEvent.MOUSE_MOVE, handleTabListItemMouseMove, false, 0, true );
				tabItem.addEventListener( MouseEvent.CLICK, handleTabListItemClickOrTap, false, 0, true );
				tabItem.addEventListener( GestureEventEx.GESTURE_TAP, handleTabListItemClickOrTap, false, 0, true );
			}

			_currentTabIdx = 0;
		}

		private function handleControllerChange(event:ControllerChangeEvent):void
		{
			tfSwitchFeatureClose.visible = event.isGamepad;
		}

		private function handleTabListItemClickOrTap( event : Event ) : void
		{
			trace( "SwitchFeaturesPopUp::handleTabListItemClickOrTap" );

			var currentTab : MenuHubTabListItem = event.currentTarget as MenuHubTabListItem;

			var index:int = _tabList.indexOf(currentTab);
			if ( index != -1 )
			{
				selectTab(index);
			}
		}

		private function handleCloseAction( event : Event = null ) : void
		{
			if ( !_isOpen )
			{
				return;
			}

			_isOpen = false;
			visible = false;

			stage.removeEventListener( GestureEvent.GESTURE_TWO_FINGER_TAP, handleGestureTwoFingerTap, false );
			stage.removeEventListener( TransformGestureEvent.GESTURE_SWIPE, handleGestureSwipe, false );
		}

		private function handleGestureTwoFingerTap( event : Event ) : void 
		{
			//Stop it so that  the main menu does not receive it.
			event.stopImmediatePropagation();
			handleCloseAction();
		}

		private function updateSwitchFeatureTopMenu()
		{
			if(_topmenuNameList && _topmenuNameList.length > 3)
			{
				_topmenuNameList[TAB_INDEX_GYRO].label = "[[menu_panel_console_features_gyroscope_title]]";
				_topmenuNameList[TAB_INDEX_MOTION].label = "[[menu_panel_console_features_motionpatterns_title]]";
				_topmenuNameList[TAB_INDEX_MOUSE].label = "[[menu_panel_console_features_mouser_title]]";
				_topmenuNameList[TAB_INDEX_TOUCH].label = "[[menu_panel_console_features_touch_title]]";

				mcSwitchTabListItem1.setData(_topmenuNameList[TAB_INDEX_GYRO]);
				mcSwitchTabListItem2.setData(_topmenuNameList[TAB_INDEX_MOTION]);
				mcSwitchTabListItem3.setData(_topmenuNameList[TAB_INDEX_MOUSE]);
				mcSwitchTabListItem4.setData(_topmenuNameList[TAB_INDEX_TOUCH]);
			}
		}

		private function handleTabListItemMouseOver(event:MouseEvent):void
		{
			var currentTab : MenuHubTabListItem = event.currentTarget as MenuHubTabListItem;
			trace( "SwitchFeaturesPopUp::handleTabListItemMouseOver : ", currentTab, _lastMouseOveredTab );
			if( _lastMouseOveredTab != currentTab )
			{
				_lastMouseOveredTab = currentTab;
				currentTab.selected = true;
			}
		}

		private function handleTabListItemMouseOut(event:MouseEvent):void
		{
			trace( "SwitchFeaturesPopUp::handleTabListItemMouseOut" );

			var currentTab : MenuHubTabListItem = event.currentTarget as MenuHubTabListItem;
			if ( currentTab && currentTab != _currentSelectedTab )
			{
				_lastMouseOveredTab = null;
				currentTab.selected = false;
			}
		}

		private function handleTabListItemMouseMove(event:MouseEvent):void
		{
			//Restore mouse hover highlight after selection on first mouse move
			var currentTab : MenuHubTabListItem = event.currentTarget as MenuHubTabListItem;
			if ( currentTab && currentTab == _lastMouseOveredTab )
			{
				currentTab.selected = true;
			}
		}

		private function openPreviousTab( event : Event = null ) : void
		{
			var index:int = _currentTabIdx;
			if (--index < 0)
			{
				index = TAB_CIRCULAR_NAV ? TAB_INDEX_MAX : 0;
			}

			selectTab(index);
		}

		private function openNextTab( event : Event = null ) : void
		{
			var index:int = _currentTabIdx;
			if (++index > TAB_INDEX_MAX)
			{
				index = TAB_CIRCULAR_NAV ? 0 : TAB_INDEX_MAX;
			}

			selectTab(index);
		}

		private function selectTab(index:int):void
		{
			_currentTabIdx = index;
			_currentSelectedTab = _tabList[ index ];
			selectTabListItem(index);

			if(tfSwitchFeatureDescription)
			{
				switch(index)
				{
					case TAB_INDEX_GYRO:
						tfSwitchFeatureDescriptionTitle.htmlText= "[[menu_panel_console_features_gyroscope_title]]";
						tfSwitchFeatureDescription.htmlText = "[[menu_panel_console_features_gyroscope_description]]";
					break;

					case TAB_INDEX_MOTION:
						tfSwitchFeatureDescriptionTitle.htmlText= "[[menu_panel_console_features_motionpatterns_title]]";
						tfSwitchFeatureDescription.htmlText ="[[menu_panel_console_features_motionpatterns_description]]";
					break;

					case TAB_INDEX_MOUSE:
						tfSwitchFeatureDescriptionTitle.htmlText= "[[menu_panel_console_features_mouser_title]]";
						tfSwitchFeatureDescription.htmlText = "[[menu_panel_console_features_mouser_description]]";
					break;

					case TAB_INDEX_TOUCH:
						tfSwitchFeatureDescriptionTitle.htmlText= "[[menu_panel_console_features_touch_title]]";
						tfSwitchFeatureDescription.htmlText ="[[menu_panel_console_features_touch_description]]";
					break;
				}
			}
			
			tfSwitchFeatureDescriptionTitle.y = ( tfSwitchFeatureDescriptionTitle.numLines > 1 ) ? 275 : 300;
			
			loadAnimation(index);
		}

		private function handleGestureSwipe( event : TransformGestureEvent ) : void
		{
			switch( event.rotation )
			{
				case TransformGestureEventEx.GESTURE_DIRECTION_RIGHT : openNextTab(); break;
				case TransformGestureEventEx.GESTURE_DIRECTION_LEFT : openPreviousTab(); break;
			}
		}

		private function loadAnimation(index:int)
		{	
			switch(index)
			{
				case TAB_INDEX_GYRO : playVideoFile("gyro_aiming_bomb"); break;
				case TAB_INDEX_MOTION : playVideoFile("horse_summon"); break;
				case TAB_INDEX_MOUSE : playVideoFile("mouser"); break;
				case TAB_INDEX_TOUCH : playVideoFile("touch_screen_swipe_pinch"); break;
			}
		}

		private function selectTabListItem( index:int )
		{
			for (var i:int = 0; i < _tabList.length; i++)
			{
				_tabList[i].selected = false;
			}

			if (index >= 0 && index < _tabList.length)
			{
				_tabList[index].selected = true;
			}
		}

		private function playVideoFile( name : String)
		{			
			if(mcVideoObject)
			{		
				mcVideoObject.visible = true;
				mcVideoObject.PlayVideo("movies\\gui\\embedded\\tutorials\\switch2\\" + name + ".usm", true);							
			}
			else
			{
				trace( "DebugTutorial GlossaryTutorial: NOMC:"+ name );
			}
		}
	}
}